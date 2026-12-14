import 'package:drift/drift.dart';

import '../database/app_database.dart';

class LocalDatabaseService {
  final AppDatabase database;

  LocalDatabaseService(this.database);

  // ============================================================
  // STUDENT METHODS
  // ============================================================

  Future<int> saveStudent({
    required String studentUuid,
    required String name,
    required String rollNumber,
    String? college,
    String? department,
    int? year,
    String? imagePath,
    String? embedding,
  }) {
    return database.insertStudent(
      StudentsCompanion.insert(
        studentUuid: studentUuid,
        name: name,
        rollNumber: rollNumber,
        college: Value(college),
        department: Value(department),
        year: Value(year),
        imagePath: Value(imagePath),
        embedding: Value(embedding),
      ),
    );
  }

  Future<List<Student>> getStudents() {
    return database.getAllStudents();
  }

  Future<Student?> findStudent(String rollNumber) {
    return database.getStudentByRollNumber(rollNumber);
  }

  // ============================================================
  // MEAL METHODS
  // ============================================================

  // Check whether this student has already received this meal
  // on the specified date.
  Future<bool> hasMeal({
    required String studentUuid,
    required String date,
    required String meal,
  }) async {
    final existingMeal = await database.findMealLog(
      studentUuid: studentUuid,
      date: date,
      meal: meal,
    );

    return existingMeal != null;
  }

  // Save a meal record in SQLite.
  Future<int> saveMeal({
    required String studentUuid,
    required String name,
    required String rollNumber,
    required String meal,
    required String date,
    required DateTime timestamp,
    String? college,
    String? department,
    int? year,
    String verificationMethod = 'Face Recognition',
    double? matchScore,
    String? imagePath,
  }) {
    return database.insertMealLog(
      MealLogsCompanion.insert(
        studentUuid: studentUuid,
        name: name,
        rollNumber: rollNumber,
        college: Value(college),
        department: Value(department),
        year: Value(year),
        meal: meal,
        date: date,
        timestamp: timestamp,
        verificationMethod: Value(verificationMethod),
        matchScore: Value(matchScore),
        imagePath: Value(imagePath),
      ),
    );
  }

  // Retrieve all saved meal records.
  Future<List<MealLog>> getMealLogs() {
    return database.getAllMealLogs();
  }

  // Retrieve meal records for a specific date.
  Future<List<MealLog>> getMealLogsForDate(String date) async {
    final query = database.select(database.mealLogs)
      ..where((table) => table.date.equals(date))
      ..orderBy([
        (table) =>
            OrderingTerm(expression: table.timestamp, mode: OrderingMode.desc),
      ]);

    return query.get();
  }
}
