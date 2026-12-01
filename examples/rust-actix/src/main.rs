use actix_web::{web, App, HttpResponse, HttpServer, Responder};
use serde::{Deserialize, Serialize};
use std::sync::Mutex;

/// Represents a task in the system.
#[derive(Debug, Serialize, Deserialize, Clone)]
struct Task {
    id: u32,
    title: String,
    completed: bool,
}

/// Shared application state.
struct AppState {
    tasks: Mutex<Vec<Task>>,
}

/// Health check endpoint.
async fn health() -> impl Responder {
    HttpResponse::Ok().json(serde_json::json!({
        "status": "healthy",
        "message": "Welcome to Harbook Rust Actix Example API"
    }))
}

/// Detailed health check endpoint.
async fn health_detail(data: web::Data<AppState>) -> impl Responder {
    let tasks = data.tasks.lock().unwrap();
    HttpResponse::Ok().json(serde_json::json!({
        "status": "healthy",
        "version": "1.0.0",
        "tasks_count": tasks.len()
    }))
}

/// List all tasks.
async fn list_tasks(data: web::Data<AppState>) -> impl Responder {
    let tasks = data.tasks.lock().unwrap();
    HttpResponse::Ok().json(tasks.clone())
}

/// Request body for creating a new task.
#[derive(Deserialize)]
struct CreateTaskRequest {
    title: String,
}

/// Create a new task.
async fn create_task(
    data: web::Data<AppState>,
    body: web::Json<CreateTaskRequest>,
) -> impl Responder {
    let mut tasks = data.tasks.lock().unwrap();

    let new_id = tasks.iter().map(|t| t.id).max().unwrap_or(0) + 1;

    let new_task = Task {
        id: new_id,
        title: body.title.clone(),
        completed: false,
    };

    tasks.push(new_task.clone());

    HttpResponse::Created().json(new_task)
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    let data = web::Data::new(AppState {
        tasks: Mutex::new(vec![
            Task {
                id: 1,
                title: "Learn Rust".to_string(),
                completed: true,
            },
            Task {
                id: 2,
                title: "Build Actix API".to_string(),
                completed: false,
            },
        ]),
    });

    println!("Server running at http://localhost:8080");

    HttpServer::new(move || {
        App::new()
            .app_data(data.clone())
            .route("/", web::get().to(health))
            .route("/health", web::get().to(health_detail))
            .route("/api/tasks", web::get().to(list_tasks))
            .route("/api/tasks", web::post().to(create_task))
    })
    .bind("0.0.0.0:8080")?
    .run()
    .await
}

#[cfg(test)]
mod tests {
    use super::*;
    use actix_web::test;

    #[actix_rt::test]
    async fn test_health() {
        let app = test::init_service(App::new().route("/", web::get().to(health))).await;

        let req = test::TestRequest::get().uri("/").to_request();
        let resp = test::call_service(&app, req).await;

        assert!(resp.status().is_success());
    }

    #[actix_rt::test]
    async fn test_list_tasks() {
        let data = web::Data::new(AppState {
            tasks: Mutex::new(vec![Task {
                id: 1,
                title: "Test Task".to_string(),
                completed: false,
            }]),
        });

        let app = test::init_service(
            App::new()
                .app_data(data)
                .route("/api/tasks", web::get().to(list_tasks)),
        )
        .await;

        let req = test::TestRequest::get().uri("/api/tasks").to_request();
        let resp = test::call_service(&app, req).await;

        assert!(resp.status().is_success());
    }

    #[actix_rt::test]
    async fn test_create_task() {
        let data = web::Data::new(AppState {
            tasks: Mutex::new(vec![]),
        });

        let app = test::init_service(
            App::new()
                .app_data(data)
                .route("/api/tasks", web::post().to(create_task)),
        )
        .await;

        let req = test::TestRequest::post()
            .uri("/api/tasks")
            .set_json(serde_json::json!({"title": "New Test Task"}))
            .to_request();

        let resp = test::call_service(&app, req).await;

        assert!(resp.status().is_success());
    }
}