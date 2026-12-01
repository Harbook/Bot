using Microsoft.AspNetCore.Mvc;

var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

// In-memory storage for demo purposes
var notes = new List<Note>
{
    new Note(1, "First Note", "This is the first note"),
    new Note(2, "Second Note", "This is the second note")
};

var nextId = 3;

// Health check endpoint
app.MapGet("/", () => Results.Ok(new
{
    status = "healthy",
    message = "Welcome to Harbook .NET WebAPI Example"
}));

// Detailed health check
app.MapGet("/health", () => Results.Ok(new
{
    status = "healthy",
    version = "1.0.0",
    notesCount = notes.Count
}));

// List all notes
app.MapGet("/api/notes", () => Results.Ok(notes));

// Create a new note
app.MapPost("/api/notes", (CreateNoteRequest request) =>
{
    if (string.IsNullOrWhiteSpace(request.Title))
    {
        return Results.BadRequest(new { error = "Title is required" });
    }

    var newNote = new Note(nextId++, request.Title, request.Content);
    notes.Add(newNote);

    return Results.Created($"/api/notes/{newNote.Id}", newNote);
});

app.Run();

// Record definitions
public record Note(int Id, string Title, string Content);
public record CreateNoteRequest(string Title, string Content = "");