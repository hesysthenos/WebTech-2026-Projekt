// Send an error in the format from docs/API.md
const sendError = (res, status, code, message, fields) => {
  return res.status(status).json({ error: { code, message, fields } });
};

// No route matched
const notFound = (req, res) => {
  sendError(res, 404, 'NOT_FOUND', 'Route not found.');
};

// Express needs all four parameters to detect an error handler
const errorHandler = (error, req, res, next) => {
  if (error.type === 'entity.parse.failed') {
    return sendError(res, 400, 'VALIDATION_ERROR', 'Invalid JSON.');
  }
  console.error(error);
  sendError(res, 500, 'INTERNAL_ERROR', 'Something went wrong.');
};

module.exports = { sendError, notFound, errorHandler };
