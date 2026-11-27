const test = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const { createApp } = require('../app');

async function withServer(app, fn) {
  const server = http.createServer(app);
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  const baseUrl = `http://127.0.0.1:${port}`;
  try {
    await fn(baseUrl);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
}

test('GET /api/health returns ok status', async () => {
  await withServer(createApp({ httpClient: {} }), async (baseUrl) => {
    const res = await fetch(`${baseUrl}/api/health`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.deepEqual(body, { status: 'ok' });
  });
});

test('GET /api/coins maps CoinGecko markets payload', async () => {
  let capturedParams;
  const fakeClient = {
    async get(url, config) {
      assert.equal(url, '/coins/markets');
      capturedParams = config.params;
      return {
        data: [
          {
            id: 'bitcoin',
            symbol: 'btc',
            name: 'Bitcoin',
            image: 'https://example.com/btc.png',
            current_price: 95420.5,
            market_cap: 1889000000000,
            market_cap_rank: 1,
            total_volume: 42150000000,
            high_24h: 96500,
            low_24h: 93800,
            price_change_percentage_24h: 2.34,
            circulating_supply: 19785000,
            total_supply: 19785000,
            max_supply: 21000000,
          },
        ],
      };
    },
  };

  await withServer(createApp({ httpClient: fakeClient }), async (baseUrl) => {
    const res = await fetch(`${baseUrl}/api/coins?page=1&per_page=25`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(capturedParams.per_page, 25);
    assert.equal(capturedParams.vs_currency, 'usd');
    assert.equal(body.coins.length, 1);
    assert.equal(body.coins[0].id, 'bitcoin');
    assert.equal(body.coins[0].current_price, 95420.5);
  });
});

test('GET /api/coins/:id maps nested CoinGecko detail payload', async () => {
  const fakeClient = {
    async get(url) {
      assert.equal(url, '/coins/bitcoin');
      return {
        data: {
          id: 'bitcoin',
          symbol: 'btc',
          name: 'Bitcoin',
          image: { large: 'https://example.com/btc-large.png' },
          description: { en: 'Digital currency.' },
          market_cap_rank: 1,
          market_data: {
            current_price: { usd: 95420.5 },
            price_change_percentage_24h: 2.34,
            price_change_percentage_7d: 5.12,
            price_change_percentage_30d: 14.8,
            market_cap: { usd: 1889000000000 },
            total_volume: { usd: 42150000000 },
            high_24h: { usd: 96500 },
            low_24h: { usd: 93800 },
            circulating_supply: 19785000,
            total_supply: 19785000,
            max_supply: 21000000,
            ath: { usd: 99500 },
            atl: { usd: 67.81 },
          },
        },
      };
    },
  };

  await withServer(createApp({ httpClient: fakeClient }), async (baseUrl) => {
    const res = await fetch(`${baseUrl}/api/coins/bitcoin`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.id, 'bitcoin');
    assert.equal(body.image, 'https://example.com/btc-large.png');
    assert.equal(body.current_price, 95420.5);
    assert.equal(body.ath, 99500);
  });
});

test('GET /api/coins/:id/chart maps timestamp-price pairs and validates days', async () => {
  const fakeClient = {
    async get(url, config) {
      assert.equal(url, '/coins/bitcoin/market_chart');
      assert.equal(config.params.days, 30);
      return {
        data: {
          prices: [
            [1732550400000, 93120.45],
            [1732554000000, 93480.1],
          ],
        },
      };
    },
  };

  await withServer(createApp({ httpClient: fakeClient }), async (baseUrl) => {
    const okRes = await fetch(`${baseUrl}/api/coins/bitcoin/chart?days=30`);
    assert.equal(okRes.status, 200);
    const body = await okRes.json();
    assert.equal(body.coin_id, 'bitcoin');
    assert.equal(body.days, '30');
    assert.deepEqual(body.prices, [
      { timestamp: 1732550400000, price: 93120.45 },
      { timestamp: 1732554000000, price: 93480.1 },
    ]);

    const badRes = await fetch(`${baseUrl}/api/coins/bitcoin/chart?days=abc`);
    assert.equal(badRes.status, 400);
  });
});

test('GET /api/market-stats maps CoinGecko global stats payload', async () => {
  const fakeClient = {
    async get(url) {
      assert.equal(url, '/global');
      return {
        data: {
          data: {
            active_cryptocurrencies: 15240,
            markets: 1180,
            total_market_cap: { usd: 3180000000000 },
            total_volume: { usd: 142500000000 },
            market_cap_change_percentage_24h_usd: 1.85,
            market_cap_percentage: { btc: 58.42, eth: 12.15 },
            updated_at: 1732620000,
          },
        },
      };
    },
  };

  await withServer(createApp({ httpClient: fakeClient }), async (baseUrl) => {
    const res = await fetch(`${baseUrl}/api/market-stats`);
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.active_cryptocurrencies, 15240);
    assert.equal(body.total_market_cap_usd, 3180000000000);
    assert.equal(body.btc_dominance, 58.42);
    assert.equal(body.eth_dominance, 12.15);
  });
});

test('forwards upstream 429 rate-limit and timeout errors directly', async () => {
  const rateLimitClient = {
    async get() {
      const err = new Error('Too Many Requests');
      err.response = { status: 429, data: {} };
      throw err;
    },
  };

  await withServer(createApp({ httpClient: rateLimitClient }), async (baseUrl) => {
    const res = await fetch(`${baseUrl}/api/coins`);
    assert.equal(res.status, 429);
    const body = await res.json();
    assert.match(body.error, /rate limit/i);
  });

  const timeoutClient = {
    async get() {
      const err = new Error('timeout');
      err.code = 'ECONNABORTED';
      throw err;
    },
  };

  await withServer(createApp({ httpClient: timeoutClient }), async (baseUrl) => {
    const res = await fetch(`${baseUrl}/api/market-stats`);
    assert.equal(res.status, 504);
    const body = await res.json();
    assert.match(body.error, /timed out/i);
  });
});

test('returns 502 instead of fallback data when upstream payload shape is invalid', async () => {
  const malformedClient = {
    async get() {
      return { data: { unexpected: true } };
    },
  };

  await withServer(createApp({ httpClient: malformedClient }), async (baseUrl) => {
    const coinsRes = await fetch(`${baseUrl}/api/coins`);
    assert.equal(coinsRes.status, 502);

    const statsRes = await fetch(`${baseUrl}/api/market-stats`);
    assert.equal(statsRes.status, 502);

    const detailRes = await fetch(`${baseUrl}/api/coins/bitcoin`);
    assert.equal(detailRes.status, 502);

    const chartRes = await fetch(`${baseUrl}/api/coins/bitcoin/chart?days=7`);
    assert.equal(chartRes.status, 502);
  });
});
