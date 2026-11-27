require('dotenv').config();

const { createApp } = require('./app');

const port = Number.parseInt(process.env.PORT || '3000', 10);

const app = createApp();

app.listen(port, () => {
  console.log(`Crypto research backend listening on http://localhost:${port}`);
});
