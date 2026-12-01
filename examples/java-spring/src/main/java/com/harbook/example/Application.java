package com.harbook.example;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicLong;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

/**
 * Main Spring Boot application class.
 */
@SpringBootApplication
@RestController
public class Application {

    private final List<Product> products = new ArrayList<>();
    private final AtomicLong idCounter = new AtomicLong(0);

    public Application() {
        products.add(new Product(idCounter.incrementAndGet(), "Laptop", 999.99));
        products.add(new Product(idCounter.incrementAndGet(), "Mouse", 29.99));
    }

    public static void main(String[] args) {
        SpringApplication.run(Application.class, args);
    }

    /** Health check endpoint. */
    @GetMapping("/")
    public ResponseEntity<Map<String, String>> health() {
        return ResponseEntity.ok(
            Map.of(
                "status", "healthy",
                "message", "Welcome to Harbook Java Spring Example API"
            )
        );
    }

    /** Detailed health check endpoint. */
    @GetMapping("/health")
    public ResponseEntity<Map<String, Object>> healthDetail() {
        return ResponseEntity.ok(
            Map.of(
                "status", "healthy",
                "version", "1.0.0",
                "productsCount", products.size()
            )
        );
    }

    /** List all products. */
    @GetMapping("/api/products")
    public ResponseEntity<List<Product>> listProducts() {
        return ResponseEntity.ok(products);
    }

    /** Get a single product by ID. */
    @GetMapping("/api/products/{id}")
    public ResponseEntity<?> getProduct(@PathVariable long id) {
        Optional<Product> product =
            products.stream().filter(p -> p.id() == id).findFirst();

        if (product.isEmpty()) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(Map.of("error", "Product not found"));
        }

        return ResponseEntity.ok(product.get());
    }

    /** Create a new product. */
    @PostMapping("/api/products")
    public ResponseEntity<?> createProduct(@Valid @RequestBody CreateProductRequest request) {
        Product newProduct =
            new Product(
                idCounter.incrementAndGet(),
                request.name(),
                request.price()
            );

        products.add(newProduct);

        return ResponseEntity.status(HttpStatus.CREATED).body(newProduct);
    }

    /** Product record. */
    public record Product(long id, String name, double price) {}

    /** Request body for creating a product. */
    public record CreateProductRequest(
        @NotBlank(message = "Name is required") String name,
        @Positive(message = "Price must be positive") double price
    ) {}
}