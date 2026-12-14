import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('Student')
class Students extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get studentUuid => text().unique()();

  TextColumn get name => text()();

  TextColumn get rollNumber => text().unique()();

  TextColumn get college => text().nullable()();

  TextColumn get department => text().nullable()();

  IntColumn get year => integer().nullable()();

  TextColumn get imagePath => text().nullable()();

  TextColumn get embedding => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('MealLog')
class MealLogs extends Table {
  // Student's existing unique ID
  TextColumn get studentUuid => text()();

  TextColumn get name => text()();

  TextColumn get rollNumber => text()();

  TextColumn get college => text().nullable()();

  TextColumn get department => text().nullable()();

  IntColumn get year => integer().nullable()();

  // Example: Breakfast, Lunch, Dinner
  TextColumn get meal => text()();

  // Store date as YYYY-MM-DD
  TextColumn get date => text()();

  DateTimeColumn get timestamp => dateTime()();

  TextColumn get verificationMethod =>
      text().withDefault(const Constant('Face Recognition'))();

  RealColumn get matchScore => real().nullable()();

  TextColumn get imagePath => text().nullable()();

  // Prevent the same student from receiving the same meal
  // more than once on the same date.
  @override
  Set<Column<Object>> get primaryKey => {studentUuid, date, meal};
}

@DriftDatabase(tables: [Students, MealLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  // Preserve the existing student table and create the
  // meal table when upgrading an existing version 1 database.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(mealLogs);
      }
    },
  );

  Future<int> insertStudent(StudentsCompanion student) {
    return into(students).insert(student);
  }

  Future<List<Student>> getAllStudents() {
    return select(students).get();
  }

  Future<Student?> getStudentByRollNumber(String rollNumber) {
    return (select(
      students,
    )..where((table) => table.rollNumber.equals(rollNumber))).getSingleOrNull();
  }

  Future<int> insertMealLog(MealLogsCompanion mealLog) {
    return into(mealLogs).insert(mealLog);
  }

  Future<List<MealLog>> getAllMealLogs() {
    return (select(mealLogs)..orderBy([
          (table) => OrderingTerm(
            expression: table.timestamp,
            mode: OrderingMode.desc,
          ),
        ]))
        .get();
  }

  Future<MealLog?> findMealLog({
    required String studentUuid,
    required String date,
    required String meal,
  }) {
    return (select(mealLogs)..where(
          (table) =>
              table.studentUuid.equals(studentUuid) &
              table.date.equals(date) &
              table.meal.equals(meal),
        ))
        .getSingleOrNull();
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'hostel_food_database');
}
