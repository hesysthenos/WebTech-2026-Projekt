const jwt = require('jsonwebtoken');
const { sendError } = require('./errors');

// Usage: router.get('/', checkAuth, checkRole('MANAGER'), (req, res) => { ... });

// Verify the token and store its data in req.user
const checkAuth = (req, res, next) => {
  try {
    const token = req.headers.authorization.replace('Bearer ', '');
    req.user = jwt.verify(token, process.env.JWT_SECRET);
  } catch (error) {
    return sendError(res, 401, 'UNAUTHORIZED', 'Please log in.');
  }
  next();
};

// Only allow the given roles, runs after checkAuth
const checkRole = (...roles) => {
  return (req, res, next) => {
    if (!roles.includes(req.user.role)) {
      return sendError(res, 403, 'FORBIDDEN', 'You are not allowed to do this.');
    }
    next();
  };
};

module.exports = { checkAuth, checkRole };
