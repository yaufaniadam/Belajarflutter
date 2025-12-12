// This class represents a single task (Todo item) in our application.
class Todo {
  // Unique ID for the task (auto-incremented by the database).
  // It can be null before it is inserted into the database.
  final int? id;

  // The title or description of the task.
  final String title;

  // Status of the task: 1 for true (completed), 0 for false (incomplete).
  // SQLite doesn't have a boolean type, so we use integer (0 or 1).
  final int isDone;

  // Constructor
  Todo({
    this.id,
    required this.title,
    this.isDone = 0, // Default to 0 (incomplete)
  });

  // Convert a Todo object into a Map object.
  // This is necessary because SQLite works with Maps.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
    };
  }

  // Convert a Map object into a Todo object.
  // This is necessary when we retrieve data from the database.
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'],
    );
  }

  // A method to create a copy of this Todo but with some fields replaced.
  // Useful for updating the state (immutability).
  Todo copyWith({int? id, String? title, int? isDone}) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}
