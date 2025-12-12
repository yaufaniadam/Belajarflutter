import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo.dart';

// DatabaseHelper is a singleton class to ensure we only have one instance
// of the database connection throughout the app.
class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  // The database variable
  static Database? _database;

  // Getter for the database.
  // If it's not initialized, we initialize it.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize the database
  Future<Database> _initDatabase() async {
    // Get the default path for databases on Android/iOS
    String path = join(await getDatabasesPath(), 'todo_database.db');

    // Open the database (creating it if it doesn't exist)
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Code to create the table when the database is created for the first time
  Future _onCreate(Database db, int version) async {
    // executing SQL query to create the table
    await db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        isDone INTEGER
      )
    ''');
  }

  // CRUD OPERATIONS

  // 1. Insert a new Todo
  Future<int> insertTodo(Todo todo) async {
    Database db = await database;
    // insert returns the id of the newly inserted row
    return await db.insert(
      'todos',
      todo.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, // Replace if ID conflicts (rare here)
    );
  }

  // 2. Get all Todos
  Future<List<Todo>> getTodos() async {
    Database db = await database;
    // query all rows
    final List<Map<String, dynamic>> maps = await db.query('todos', orderBy: "id DESC");

    // Convert List<Map> to List<Todo>
    return List.generate(maps.length, (i) {
      return Todo.fromMap(maps[i]);
    });
  }

  // 3. Update a Todo
  Future<int> updateTodo(Todo todo) async {
    Database db = await database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?', // Ensure we only update the row with the matching ID
      whereArgs: [todo.id],
    );
  }

  // 4. Delete a Todo
  Future<int> deleteTodo(int id) async {
    Database db = await database;
    return await db.delete(
      'todos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
