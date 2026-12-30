const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../pool');
const { sendError } = require('../middleware/errors');

const router = express.Router();

router.post('/login', async (req, res) => {
  const { email, password } = req.body ?? {};

  const fields = {};
  if (!email || typeof email !== 'string') fields.email = 'Email is required.';
  if (!password || typeof password !== 'string') fields.password = 'Password is required.';
  if (Object.keys(fields).length > 0) {
    return sendError(res, 400, 'VALIDATION_ERROR', 'Please check your input.', fields);
  }

  const result = await pool.query(
    `SELECT id, tenant_id, email, password_hash, first_name, last_name, phone, role
     FROM users WHERE email = $1 AND is_active`,
    [email.trim().toLowerCase()],
  );

  // Same message for both cases, so nobody can find out which emails exist
  if (result.rows.length === 0 || !(await bcrypt.compare(password, result.rows[0].password_hash))) {
    return sendError(res, 401, 'UNAUTHORIZED', 'Wrong email or password.');
  }

  // Everything except the hash goes to the client
  const { password_hash, ...user } = result.rows[0];
  const token = jwt.sign(
    { user_id: user.id, tenant_id: user.tenant_id, role: user.role },
    process.env.JWT_SECRET,
    { expiresIn: '1h' },
  );
  res.status(200).json({ token, user });
});

module.exports = router;
