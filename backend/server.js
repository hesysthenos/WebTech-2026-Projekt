const express = require('express');
const cors = require('cors');
const authRoutes = require('./routes/auth');
const { notFound, errorHandler } = require('./middleware/errors');

const app = express();

app.use(express.static('public'));
app.use(cors());
app.use(express.json());

// Add routes here, e.g. app.use('/api/tickets', ticketRoutes);
app.use('/api/auth', authRoutes);

app.get('/', (req, res) => {
  res.setHeader('Content-Type', 'text/html');
  res.status(200).send('Test API Service for WebDev Tutorial');
});

// Must stay after all routes
app.use(notFound);
app.use(errorHandler);

const port = 3000;
app.listen(port, () => {
  console.log(`Server running on http://localhost:${port}`);
});
