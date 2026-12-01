/**
 * Express REST API entry point.
 */

const express = require("express");

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(express.json());

// In-memory storage for demo purposes
const users = [
  { id: 1, name: "Alice Johnson", email: "alice@example.com" },
  { id: 2, name: "Bob Smith", email: "bob@example.com" },
];

/**
 * Health check endpoint.
 */
app.get("/", (req, res) => {
  res.json({
    status: "healthy",
    message: "Welcome to Harbook Node.js Example API",
    timestamp: new Date().toISOString(),
  });
});

/**
 * List all users.
 */
app.get("/api/users", (req, res) => {
  res.json(users);
});

/**
 * Get a single user by ID.
 */
app.get("/api/users/:id", (req, res) => {
  const userId = parseInt(req.params.id, 10);
  const user = users.find((u) => u.id === userId);

  if (!user) {
    return res.status(404).json({ error: "User not found" });
  }

  res.json(user);
});

/**
 * Create a new user.
 */
app.post("/api/users", (req, res) => {
  const { name, email } = req.body;

  if (!name || !email) {
    return res
      .status(400)
      .json({ error: "Name and email are required fields" });
  }

  const newUser = {
    id: users.length > 0 ? users[users.length - 1].id + 1 : 1,
    name,
    email,
  };

  users.push(newUser);
  res.status(201).json(newUser);
});

/**
 * Detailed health check.
 */
app.get("/health", (req, res) => {
  res.json({
    status: "healthy",
    version: "1.0.0",
    uptime: process.uptime(),
    usersCount: users.length,
  });
});

// Start server only when run directly (not during tests)
if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
  });
}

module.exports = app;