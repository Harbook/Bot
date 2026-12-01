package main

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
)

// Book represents a book in the library.
type Book struct {
	ID     int     `json:"id"`
	Title  string  `json:"title"`
	Author string  `json:"author"`
	Price  float64 `json:"price"`
}

// In-memory storage for demo purposes.
var books = []Book{
	{ID: 1, Title: "The Go Programming Language", Author: "Alan Donovan", Price: 39.99},
	{ID: 2, Title: "Learning Go", Author: "Jon Bodner", Price: 49.99},
}

func main() {
	r := gin.Default()

	// Health check
	r.GET("/", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status":  "healthy",
			"message": "Welcome to Harbook Go Gin Example API",
		})
	})

	// Detailed health check
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{
			"status":     "healthy",
			"version":    "1.0.0",
			"booksCount": len(books),
		})
	})

	// List all books
	r.GET("/api/books", func(c *gin.Context) {
		c.JSON(http.StatusOK, books)
	})

	// Get book by ID
	r.GET("/api/books/:id", func(c *gin.Context) {
		id, err := strconv.Atoi(c.Param("id"))
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid book ID"})
			return
		}

		for _, book := range books {
			if book.ID == id {
				c.JSON(http.StatusOK, book)
				return
			}
		}

		c.JSON(http.StatusNotFound, gin.H{"error": "Book not found"})
	})

	// Create a new book
	r.POST("/api/books", func(c *gin.Context) {
		var newBook Book
		if err := c.ShouldBindJSON(&newBook); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request body"})
			return
		}

		if newBook.Title == "" || newBook.Author == "" {
			c.JSON(http.StatusBadRequest, gin.H{"error": "Title and author are required"})
			return
		}

		newBook.ID = len(books) + 1
		books = append(books, newBook)

		c.JSON(http.StatusCreated, newBook)
	})

	r.Run(":8080")
}
