const express = require('express');
const axios = require('axios');

const DEFAULT_COINGECKO_BASE_URL = 'https://api.coingecko.com/api/v3';

function createCoinGeckoClient({ baseUrl, apiKey }) {
  const headers = {
    Accept: 'application/json',
  };

  if (apiKey && apiKey.trim().length > 0) {
    headers['x-cg-demo-api-key'] = apiKey.trim();
  }

  return axios.create({
    baseURL: baseUrl || DEFAULT_COINGECKO_BASE_URL,
    timeout: 10000,
    headers,
  });
}

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function mapCoin(coin) {
  return {
    id: coin.id,
    symbol: coin.symbol,
    name: coin.name,
    image: coin.image || null,
    current_price: coin.current_price ?? null,
    market_cap: coin.market_cap ?? null,
    market_cap_rank: coin.market_cap_rank ?? null,
    total_volume: coin.total_volume ?? null,
    high_24h: coin.high_24h ?? null,
    low_24h: coin.low_24h ?? null,
    price_change_percentage_24h: coin.price_change_percentage_24h ?? null,
    circulating_supply: coin.circulating_supply ?? null,
    total_supply: coin.total_supply ?? null,
    max_supply: coin.max_supply ?? null,
  };
}

function mapCoinDetail(data) {
  const marketData = data.market_data || {};
  return {
    id: data.id,
    symbol: data.symbol,
    name: data.name,
    image: data.image?.large || data.image?.small || data.image?.thumb || null,
    description: data.description?.en || null,
    market_cap_rank: data.market_cap_rank ?? null,
    current_price: marketData.current_price?.usd ?? null,
    price_change_percentage_24h:
      marketData.price_change_percentage_24h ?? null,
    price_change_percentage_7d: marketData.price_change_percentage_7d ?? null,
    price_change_percentage_30d:
      marketData.price_change_percentage_30d ?? null,
    market_cap: marketData.market_cap?.usd ?? null,
    total_volume: marketData.total_volume?.usd ?? null,
    high_24h: marketData.high_24h?.usd ?? null,
    low_24h: marketData.low_24h?.usd ?? null,
    circulating_supply: marketData.circulating_supply ?? null,
    total_supply: marketData.total_supply ?? null,
    max_supply: marketData.max_supply ?? null,
    ath: marketData.ath?.usd ?? null,
    atl: marketData.atl?.usd ?? null,
  };
}

function mapMarketStats(payload) {
  const global = payload.data;
  return {
    active_cryptocurrencies: global.active_cryptocurrencies ?? null,
    markets: global.markets ?? null,
    total_market_cap_usd: global.total_market_cap?.usd ?? null,
    total_volume_24h_usd: global.total_volume?.usd ?? null,
    market_cap_change_percentage_24h_usd:
      global.market_cap_change_percentage_24h_usd ?? null,
    btc_dominance: global.market_cap_percentage?.btc ?? null,
    eth_dominance: global.market_cap_percentage?.eth ?? null,
    updated_at: global.updated_at ?? null,
  };
}

function sendUpstreamError(err, res) {
  if (err.response) {
    const status = err.response.status;
    if (status === 429) {
      return res.status(429).json({
        error: 'CoinGecko rate limit exceeded. Please try again shortly.',
      });
    }
    if (status === 404) {
      return res.status(404).json({
        error: 'Requested cryptocurrency was not found.',
      });
    }
    const upstreamMsg = err.response.data?.error;
    return res.status(status >= 500 ? 502 : status).json({
      error:
        typeof upstreamMsg === 'string' && upstreamMsg.trim()
          ? upstreamMsg.trim()
          : 'Failed to fetch cryptocurrency data from CoinGecko.',
    });
  }

  if (err.code === 'ECONNABORTED') {
    return res.status(504).json({
      error: 'Upstream CoinGecko request timed out. Please try again.',
    });
  }

  return res.status(502).json({
    error: 'Unable to reach CoinGecko API.',
  });
}

function parsePositiveInt(value, defaultValue, { min = 1, max = 100 } = {}) {
  if (value === undefined) return defaultValue;
  const parsed = Number.parseInt(String(value), 10);
  if (!Number.isFinite(parsed) || parsed < min || parsed > max) {
    return null;
  }
  return parsed;
}

function createApp({
  httpClient,
  baseUrl = process.env.COINGECKO_BASE_URL,
  apiKey = process.env.COINGECKO_API_KEY,
} = {}) {
  const app = express();
  const client =
    httpClient || createCoinGeckoClient({ baseUrl, apiKey });

  app.get('/api/health', (_req, res) => {
    res.json({ status: 'ok' });
  });

  app.get('/api/coins', async (req, res) => {
    const page = parsePositiveInt(req.query.page, 1, { min: 1, max: 500 });
    const perPage = parsePositiveInt(req.query.per_page, 50, {
      min: 1,
      max: 100,
    });

    if (page === null || perPage === null) {
      return res.status(400).json({
        error: 'Invalid pagination parameters.',
      });
    }

    try {
      const response = await client.get('/coins/markets', {
        params: {
          vs_currency: 'usd',
          order: 'market_cap_desc',
          per_page: perPage,
          page,
          sparkline: false,
        },
      });

      if (!Array.isArray(response.data)) {
        return res.status(502).json({
          error: 'Received unexpected coin list data from CoinGecko.',
        });
      }

      return res.json({
        coins: response.data.map(mapCoin),
      });
    } catch (err) {
      return sendUpstreamError(err, res);
    }
  });

  app.get('/api/market-stats', async (_req, res) => {
    try {
      const response = await client.get('/global');
      if (!isPlainObject(response.data) || !isPlainObject(response.data.data)) {
        return res.status(502).json({
          error: 'Received unexpected market statistics from CoinGecko.',
        });
      }

      return res.json(mapMarketStats(response.data));
    } catch (err) {
      return sendUpstreamError(err, res);
    }
  });

  app.get('/api/coins/:id', async (req, res) => {
    const coinId = String(req.params.id || '').trim();
    if (!coinId) {
      return res.status(400).json({ error: 'Coin ID is required.' });
    }

    try {
      const response = await client.get(`/coins/${encodeURIComponent(coinId)}`, {
        params: {
          localization: false,
          tickers: false,
          market_data: true,
          community_data: false,
          developer_data: false,
          sparkline: false,
        },
      });

      if (!isPlainObject(response.data) || !response.data.id) {
        return res.status(502).json({
          error: 'Received unexpected coin details from CoinGecko.',
        });
      }

      return res.json(mapCoinDetail(response.data));
    } catch (err) {
      return sendUpstreamError(err, res);
    }
  });

  app.get('/api/coins/:id/chart', async (req, res) => {
    const coinId = String(req.params.id || '').trim();
    const days = parsePositiveInt(req.query.days, 7, { min: 1, max: 365 });

    if (!coinId) {
      return res.status(400).json({ error: 'Coin ID is required.' });
    }
    if (days === null) {
      return res.status(400).json({ error: 'Invalid days parameter.' });
    }

    try {
      const response = await client.get(
        `/coins/${encodeURIComponent(coinId)}/market_chart`,
        {
          params: {
            vs_currency: 'usd',
            days,
          },
        },
      );

      if (!isPlainObject(response.data) || !Array.isArray(response.data.prices)) {
        return res.status(502).json({
          error: 'Received unexpected chart data from CoinGecko.',
        });
      }

      const prices = response.data.prices
        .filter((pair) => Array.isArray(pair) && pair.length >= 2)
        .map(([timestamp, price]) => ({ timestamp, price }));

      return res.json({
        coin_id: coinId,
        days: String(days),
        prices,
      });
    } catch (err) {
      return sendUpstreamError(err, res);
    }
  });

  return app;
}

module.exports = {
  createApp,
};
