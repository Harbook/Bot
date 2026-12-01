/**
 * Tests for the Express REST API.
 */

const request = require("supertest");
const app = require("../src/index");

describe("Health Endpoints", () => {
  test("GET / should return healthy status", async () => {
    const response = await request(app).get("/");

    expect(response.statusCode).toBe(200);
    expect(response.body.status).toBe("healthy");
    expect(response.body.message).toContain("Harbook");
  });

  test("GET /health should return detailed health info", async () => {
    const response = await request(app).get("/health");

    expect(response.statusCode).toBe(200);
    expect(response.body.status).toBe("healthy");
    expect(response.body).toHaveProperty("version");
    expect(response.body).toHaveProperty("uptime");
    expect(response.body).toHaveProperty("usersCount");
  });
});

describe("Users Endpoints", () => {
  test("GET /api/users should return list of users", async () => {
    const response = await request(app).get("/api/users");

    expect(response.statusCode).toBe(200);
    expect(Array.isArray(response.body)).toBe(true);
    expect(response.body.length).toBeGreaterThan(0);
  });

  test("GET /api/users/:id should return a single user", async () => {
    const response = await request(app).get("/api/users/1");

    expect(response.statusCode).toBe(200);
    expect(response.body).toHaveProperty("id", 1);
    expect(response.body).toHaveProperty("name");
    expect(response.body).toHaveProperty("email");
  });

  test("GET /api/users/:id should return 404 for non-existent user", async () => {
    const response = await request(app).get("/api/users/99999");

    expect(response.statusCode).toBe(404);
    expect(response.body.error).toBe("User not found");
  });

  test("POST /api/users should create a new user", async () => {
    const newUser = {
      name: "Charlie Brown",
      email: "charlie@example.com",
    };

    const response = await request(app)
      .post("/api/users")
      .send(newUser)
      .set("Content-Type", "application/json");

    expect(response.statusCode).toBe(201);
    expect(response.body).toHaveProperty("id");
    expect(response.body.name).toBe(newUser.name);
    expect(response.body.email).toBe(newUser.email);
  });

  test("POST /api/users should return 400 when fields are missing", async () => {
    const invalidUser = { name: "Incomplete User" };

    const response = await request(app)
      .post("/api/users")
      .send(invalidUser)
      .set("Content-Type", "application/json");

    expect(response.statusCode).toBe(400);
    expect(response.body.error).toContain("required");
  });
});