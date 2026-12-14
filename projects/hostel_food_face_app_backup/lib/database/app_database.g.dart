// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StudentsTable extends Students with TableInfo<$StudentsTable, Student> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentUuidMeta = const VerificationMeta(
    'studentUuid',
  );
  @override
  late final GeneratedColumn<String> studentUuid = GeneratedColumn<String>(
    'student_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rollNumberMeta = const VerificationMeta(
    'rollNumber',
  );
  @override
  late final GeneratedColumn<String> rollNumber = GeneratedColumn<String>(
    'roll_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _collegeMeta = const VerificationMeta(
    'college',
  );
  @override
  late final GeneratedColumn<String> college = GeneratedColumn<String>(
    'college',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _departmentMeta = const VerificationMeta(
    'department',
  );
  @override
  late final GeneratedColumn<String> department = GeneratedColumn<String>(
    'department',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<String> embedding = GeneratedColumn<String>(
    'embedding',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentUuid,
    name,
    rollNumber,
    college,
    department,
    year,
    imagePath,
    embedding,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'students';
  @override
  VerificationContext validateIntegrity(
    Insertable<Student> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_uuid')) {
      context.handle(
        _studentUuidMeta,
        studentUuid.isAcceptableOrUnknown(
          data['student_uuid']!,
          _studentUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentUuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('roll_number')) {
      context.handle(
        _rollNumberMeta,
        rollNumber.isAcceptableOrUnknown(data['roll_number']!, _rollNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_rollNumberMeta);
    }
    if (data.containsKey('college')) {
      context.handle(
        _collegeMeta,
        college.isAcceptableOrUnknown(data['college']!, _collegeMeta),
      );
    }
    if (data.containsKey('department')) {
      context.handle(
        _departmentMeta,
        department.isAcceptableOrUnknown(data['department']!, _departmentMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Student map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Student(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      rollNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_number'],
      )!,
      college: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}college'],
      ),
      department: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedding'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StudentsTable createAlias(String alias) {
    return $StudentsTable(attachedDatabase, alias);
  }
}

class Student extends DataClass implements Insertable<Student> {
  final int id;
  final String studentUuid;
  final String name;
  final String rollNumber;
  final String? college;
  final String? department;
  final int? year;
  final String? imagePath;
  final String? embedding;
  final DateTime createdAt;
  const Student({
    required this.id,
    required this.studentUuid,
    required this.name,
    required this.rollNumber,
    this.college,
    this.department,
    this.year,
    this.imagePath,
    this.embedding,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['student_uuid'] = Variable<String>(studentUuid);
    map['name'] = Variable<String>(name);
    map['roll_number'] = Variable<String>(rollNumber);
    if (!nullToAbsent || college != null) {
      map['college'] = Variable<String>(college);
    }
    if (!nullToAbsent || department != null) {
      map['department'] = Variable<String>(department);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || embedding != null) {
      map['embedding'] = Variable<String>(embedding);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StudentsCompanion toCompanion(bool nullToAbsent) {
    return StudentsCompanion(
      id: Value(id),
      studentUuid: Value(studentUuid),
      name: Value(name),
      rollNumber: Value(rollNumber),
      college: college == null && nullToAbsent
          ? const Value.absent()
          : Value(college),
      department: department == null && nullToAbsent
          ? const Value.absent()
          : Value(department),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      embedding: embedding == null && nullToAbsent
          ? const Value.absent()
          : Value(embedding),
      createdAt: Value(createdAt),
    );
  }

  factory Student.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Student(
      id: serializer.fromJson<int>(json['id']),
      studentUuid: serializer.fromJson<String>(json['studentUuid']),
      name: serializer.fromJson<String>(json['name']),
      rollNumber: serializer.fromJson<String>(json['rollNumber']),
      college: serializer.fromJson<String?>(json['college']),
      department: serializer.fromJson<String?>(json['department']),
      year: serializer.fromJson<int?>(json['year']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      embedding: serializer.fromJson<String?>(json['embedding']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentUuid': serializer.toJson<String>(studentUuid),
      'name': serializer.toJson<String>(name),
      'rollNumber': serializer.toJson<String>(rollNumber),
      'college': serializer.toJson<String?>(college),
      'department': serializer.toJson<String?>(department),
      'year': serializer.toJson<int?>(year),
      'imagePath': serializer.toJson<String?>(imagePath),
      'embedding': serializer.toJson<String?>(embedding),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Student copyWith({
    int? id,
    String? studentUuid,
    String? name,
    String? rollNumber,
    Value<String?> college = const Value.absent(),
    Value<String?> department = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
    Value<String?> embedding = const Value.absent(),
    DateTime? createdAt,
  }) => Student(
    id: id ?? this.id,
    studentUuid: studentUuid ?? this.studentUuid,
    name: name ?? this.name,
    rollNumber: rollNumber ?? this.rollNumber,
    college: college.present ? college.value : this.college,
    department: department.present ? department.value : this.department,
    year: year.present ? year.value : this.year,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    embedding: embedding.present ? embedding.value : this.embedding,
    createdAt: createdAt ?? this.createdAt,
  );
  Student copyWithCompanion(StudentsCompanion data) {
    return Student(
      id: data.id.present ? data.id.value : this.id,
      studentUuid: data.studentUuid.present
          ? data.studentUuid.value
          : this.studentUuid,
      name: data.name.present ? data.name.value : this.name,
      rollNumber: data.rollNumber.present
          ? data.rollNumber.value
          : this.rollNumber,
      college: data.college.present ? data.college.value : this.college,
      department: data.department.present
          ? data.department.value
          : this.department,
      year: data.year.present ? data.year.value : this.year,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Student(')
          ..write('id: $id, ')
          ..write('studentUuid: $studentUuid, ')
          ..write('name: $name, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('college: $college, ')
          ..write('department: $department, ')
          ..write('year: $year, ')
          ..write('imagePath: $imagePath, ')
          ..write('embedding: $embedding, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentUuid,
    name,
    rollNumber,
    college,
    department,
    year,
    imagePath,
    embedding,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Student &&
          other.id == this.id &&
          other.studentUuid == this.studentUuid &&
          other.name == this.name &&
          other.rollNumber == this.rollNumber &&
          other.college == this.college &&
          other.department == this.department &&
          other.year == this.year &&
          other.imagePath == this.imagePath &&
          other.embedding == this.embedding &&
          other.createdAt == this.createdAt);
}

class StudentsCompanion extends UpdateCompanion<Student> {
  final Value<int> id;
  final Value<String> studentUuid;
  final Value<String> name;
  final Value<String> rollNumber;
  final Value<String?> college;
  final Value<String?> department;
  final Value<int?> year;
  final Value<String?> imagePath;
  final Value<String?> embedding;
  final Value<DateTime> createdAt;
  const StudentsCompanion({
    this.id = const Value.absent(),
    this.studentUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.rollNumber = const Value.absent(),
    this.college = const Value.absent(),
    this.department = const Value.absent(),
    this.year = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.embedding = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StudentsCompanion.insert({
    this.id = const Value.absent(),
    required String studentUuid,
    required String name,
    required String rollNumber,
    this.college = const Value.absent(),
    this.department = const Value.absent(),
    this.year = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.embedding = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : studentUuid = Value(studentUuid),
       name = Value(name),
       rollNumber = Value(rollNumber);
  static Insertable<Student> custom({
    Expression<int>? id,
    Expression<String>? studentUuid,
    Expression<String>? name,
    Expression<String>? rollNumber,
    Expression<String>? college,
    Expression<String>? department,
    Expression<int>? year,
    Expression<String>? imagePath,
    Expression<String>? embedding,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentUuid != null) 'student_uuid': studentUuid,
      if (name != null) 'name': name,
      if (rollNumber != null) 'roll_number': rollNumber,
      if (college != null) 'college': college,
      if (department != null) 'department': department,
      if (year != null) 'year': year,
      if (imagePath != null) 'image_path': imagePath,
      if (embedding != null) 'embedding': embedding,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StudentsCompanion copyWith({
    Value<int>? id,
    Value<String>? studentUuid,
    Value<String>? name,
    Value<String>? rollNumber,
    Value<String?>? college,
    Value<String?>? department,
    Value<int?>? year,
    Value<String?>? imagePath,
    Value<String?>? embedding,
    Value<DateTime>? createdAt,
  }) {
    return StudentsCompanion(
      id: id ?? this.id,
      studentUuid: studentUuid ?? this.studentUuid,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      college: college ?? this.college,
      department: department ?? this.department,
      year: year ?? this.year,
      imagePath: imagePath ?? this.imagePath,
      embedding: embedding ?? this.embedding,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentUuid.present) {
      map['student_uuid'] = Variable<String>(studentUuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rollNumber.present) {
      map['roll_number'] = Variable<String>(rollNumber.value);
    }
    if (college.present) {
      map['college'] = Variable<String>(college.value);
    }
    if (department.present) {
      map['department'] = Variable<String>(department.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<String>(embedding.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudentsCompanion(')
          ..write('id: $id, ')
          ..write('studentUuid: $studentUuid, ')
          ..write('name: $name, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('college: $college, ')
          ..write('department: $department, ')
          ..write('year: $year, ')
          ..write('imagePath: $imagePath, ')
          ..write('embedding: $embedding, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MealLogsTable extends MealLogs with TableInfo<$MealLogsTable, MealLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _studentUuidMeta = const VerificationMeta(
    'studentUuid',
  );
  @override
  late final GeneratedColumn<String> studentUuid = GeneratedColumn<String>(
    'student_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rollNumberMeta = const VerificationMeta(
    'rollNumber',
  );
  @override
  late final GeneratedColumn<String> rollNumber = GeneratedColumn<String>(
    'roll_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collegeMeta = const VerificationMeta(
    'college',
  );
  @override
  late final GeneratedColumn<String> college = GeneratedColumn<String>(
    'college',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _departmentMeta = const VerificationMeta(
    'department',
  );
  @override
  late final GeneratedColumn<String> department = GeneratedColumn<String>(
    'department',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mealMeta = const VerificationMeta('meal');
  @override
  late final GeneratedColumn<String> meal = GeneratedColumn<String>(
    'meal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationMethodMeta =
      const VerificationMeta('verificationMethod');
  @override
  late final GeneratedColumn<String> verificationMethod =
      GeneratedColumn<String>(
        'verification_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('Face Recognition'),
      );
  static const VerificationMeta _matchScoreMeta = const VerificationMeta(
    'matchScore',
  );
  @override
  late final GeneratedColumn<double> matchScore = GeneratedColumn<double>(
    'match_score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    studentUuid,
    name,
    rollNumber,
    college,
    department,
    year,
    meal,
    date,
    timestamp,
    verificationMethod,
    matchScore,
    imagePath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('student_uuid')) {
      context.handle(
        _studentUuidMeta,
        studentUuid.isAcceptableOrUnknown(
          data['student_uuid']!,
          _studentUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentUuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('roll_number')) {
      context.handle(
        _rollNumberMeta,
        rollNumber.isAcceptableOrUnknown(data['roll_number']!, _rollNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_rollNumberMeta);
    }
    if (data.containsKey('college')) {
      context.handle(
        _collegeMeta,
        college.isAcceptableOrUnknown(data['college']!, _collegeMeta),
      );
    }
    if (data.containsKey('department')) {
      context.handle(
        _departmentMeta,
        department.isAcceptableOrUnknown(data['department']!, _departmentMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('meal')) {
      context.handle(
        _mealMeta,
        meal.isAcceptableOrUnknown(data['meal']!, _mealMeta),
      );
    } else if (isInserting) {
      context.missing(_mealMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('verification_method')) {
      context.handle(
        _verificationMethodMeta,
        verificationMethod.isAcceptableOrUnknown(
          data['verification_method']!,
          _verificationMethodMeta,
        ),
      );
    }
    if (data.containsKey('match_score')) {
      context.handle(
        _matchScoreMeta,
        matchScore.isAcceptableOrUnknown(data['match_score']!, _matchScoreMeta),
      );
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {studentUuid, date, meal};
  @override
  MealLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealLog(
      studentUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      rollNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roll_number'],
      )!,
      college: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}college'],
      ),
      department: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      meal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      verificationMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_method'],
      )!,
      matchScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}match_score'],
      ),
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
    );
  }

  @override
  $MealLogsTable createAlias(String alias) {
    return $MealLogsTable(attachedDatabase, alias);
  }
}

class MealLog extends DataClass implements Insertable<MealLog> {
  final String studentUuid;
  final String name;
  final String rollNumber;
  final String? college;
  final String? department;
  final int? year;
  final String meal;
  final String date;
  final DateTime timestamp;
  final String verificationMethod;
  final double? matchScore;
  final String? imagePath;
  const MealLog({
    required this.studentUuid,
    required this.name,
    required this.rollNumber,
    this.college,
    this.department,
    this.year,
    required this.meal,
    required this.date,
    required this.timestamp,
    required this.verificationMethod,
    this.matchScore,
    this.imagePath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['student_uuid'] = Variable<String>(studentUuid);
    map['name'] = Variable<String>(name);
    map['roll_number'] = Variable<String>(rollNumber);
    if (!nullToAbsent || college != null) {
      map['college'] = Variable<String>(college);
    }
    if (!nullToAbsent || department != null) {
      map['department'] = Variable<String>(department);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['meal'] = Variable<String>(meal);
    map['date'] = Variable<String>(date);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['verification_method'] = Variable<String>(verificationMethod);
    if (!nullToAbsent || matchScore != null) {
      map['match_score'] = Variable<double>(matchScore);
    }
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    return map;
  }

  MealLogsCompanion toCompanion(bool nullToAbsent) {
    return MealLogsCompanion(
      studentUuid: Value(studentUuid),
      name: Value(name),
      rollNumber: Value(rollNumber),
      college: college == null && nullToAbsent
          ? const Value.absent()
          : Value(college),
      department: department == null && nullToAbsent
          ? const Value.absent()
          : Value(department),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      meal: Value(meal),
      date: Value(date),
      timestamp: Value(timestamp),
      verificationMethod: Value(verificationMethod),
      matchScore: matchScore == null && nullToAbsent
          ? const Value.absent()
          : Value(matchScore),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
    );
  }

  factory MealLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLog(
      studentUuid: serializer.fromJson<String>(json['studentUuid']),
      name: serializer.fromJson<String>(json['name']),
      rollNumber: serializer.fromJson<String>(json['rollNumber']),
      college: serializer.fromJson<String?>(json['college']),
      department: serializer.fromJson<String?>(json['department']),
      year: serializer.fromJson<int?>(json['year']),
      meal: serializer.fromJson<String>(json['meal']),
      date: serializer.fromJson<String>(json['date']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      verificationMethod: serializer.fromJson<String>(
        json['verificationMethod'],
      ),
      matchScore: serializer.fromJson<double?>(json['matchScore']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'studentUuid': serializer.toJson<String>(studentUuid),
      'name': serializer.toJson<String>(name),
      'rollNumber': serializer.toJson<String>(rollNumber),
      'college': serializer.toJson<String?>(college),
      'department': serializer.toJson<String?>(department),
      'year': serializer.toJson<int?>(year),
      'meal': serializer.toJson<String>(meal),
      'date': serializer.toJson<String>(date),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'verificationMethod': serializer.toJson<String>(verificationMethod),
      'matchScore': serializer.toJson<double?>(matchScore),
      'imagePath': serializer.toJson<String?>(imagePath),
    };
  }

  MealLog copyWith({
    String? studentUuid,
    String? name,
    String? rollNumber,
    Value<String?> college = const Value.absent(),
    Value<String?> department = const Value.absent(),
    Value<int?> year = const Value.absent(),
    String? meal,
    String? date,
    DateTime? timestamp,
    String? verificationMethod,
    Value<double?> matchScore = const Value.absent(),
    Value<String?> imagePath = const Value.absent(),
  }) => MealLog(
    studentUuid: studentUuid ?? this.studentUuid,
    name: name ?? this.name,
    rollNumber: rollNumber ?? this.rollNumber,
    college: college.present ? college.value : this.college,
    department: department.present ? department.value : this.department,
    year: year.present ? year.value : this.year,
    meal: meal ?? this.meal,
    date: date ?? this.date,
    timestamp: timestamp ?? this.timestamp,
    verificationMethod: verificationMethod ?? this.verificationMethod,
    matchScore: matchScore.present ? matchScore.value : this.matchScore,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
  );
  MealLog copyWithCompanion(MealLogsCompanion data) {
    return MealLog(
      studentUuid: data.studentUuid.present
          ? data.studentUuid.value
          : this.studentUuid,
      name: data.name.present ? data.name.value : this.name,
      rollNumber: data.rollNumber.present
          ? data.rollNumber.value
          : this.rollNumber,
      college: data.college.present ? data.college.value : this.college,
      department: data.department.present
          ? data.department.value
          : this.department,
      year: data.year.present ? data.year.value : this.year,
      meal: data.meal.present ? data.meal.value : this.meal,
      date: data.date.present ? data.date.value : this.date,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      verificationMethod: data.verificationMethod.present
          ? data.verificationMethod.value
          : this.verificationMethod,
      matchScore: data.matchScore.present
          ? data.matchScore.value
          : this.matchScore,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLog(')
          ..write('studentUuid: $studentUuid, ')
          ..write('name: $name, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('college: $college, ')
          ..write('department: $department, ')
          ..write('year: $year, ')
          ..write('meal: $meal, ')
          ..write('date: $date, ')
          ..write('timestamp: $timestamp, ')
          ..write('verificationMethod: $verificationMethod, ')
          ..write('matchScore: $matchScore, ')
          ..write('imagePath: $imagePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    studentUuid,
    name,
    rollNumber,
    college,
    department,
    year,
    meal,
    date,
    timestamp,
    verificationMethod,
    matchScore,
    imagePath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLog &&
          other.studentUuid == this.studentUuid &&
          other.name == this.name &&
          other.rollNumber == this.rollNumber &&
          other.college == this.college &&
          other.department == this.department &&
          other.year == this.year &&
          other.meal == this.meal &&
          other.date == this.date &&
          other.timestamp == this.timestamp &&
          other.verificationMethod == this.verificationMethod &&
          other.matchScore == this.matchScore &&
          other.imagePath == this.imagePath);
}

class MealLogsCompanion extends UpdateCompanion<MealLog> {
  final Value<String> studentUuid;
  final Value<String> name;
  final Value<String> rollNumber;
  final Value<String?> college;
  final Value<String?> department;
  final Value<int?> year;
  final Value<String> meal;
  final Value<String> date;
  final Value<DateTime> timestamp;
  final Value<String> verificationMethod;
  final Value<double?> matchScore;
  final Value<String?> imagePath;
  final Value<int> rowid;
  const MealLogsCompanion({
    this.studentUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.rollNumber = const Value.absent(),
    this.college = const Value.absent(),
    this.department = const Value.absent(),
    this.year = const Value.absent(),
    this.meal = const Value.absent(),
    this.date = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.verificationMethod = const Value.absent(),
    this.matchScore = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealLogsCompanion.insert({
    required String studentUuid,
    required String name,
    required String rollNumber,
    this.college = const Value.absent(),
    this.department = const Value.absent(),
    this.year = const Value.absent(),
    required String meal,
    required String date,
    required DateTime timestamp,
    this.verificationMethod = const Value.absent(),
    this.matchScore = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : studentUuid = Value(studentUuid),
       name = Value(name),
       rollNumber = Value(rollNumber),
       meal = Value(meal),
       date = Value(date),
       timestamp = Value(timestamp);
  static Insertable<MealLog> custom({
    Expression<String>? studentUuid,
    Expression<String>? name,
    Expression<String>? rollNumber,
    Expression<String>? college,
    Expression<String>? department,
    Expression<int>? year,
    Expression<String>? meal,
    Expression<String>? date,
    Expression<DateTime>? timestamp,
    Expression<String>? verificationMethod,
    Expression<double>? matchScore,
    Expression<String>? imagePath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (studentUuid != null) 'student_uuid': studentUuid,
      if (name != null) 'name': name,
      if (rollNumber != null) 'roll_number': rollNumber,
      if (college != null) 'college': college,
      if (department != null) 'department': department,
      if (year != null) 'year': year,
      if (meal != null) 'meal': meal,
      if (date != null) 'date': date,
      if (timestamp != null) 'timestamp': timestamp,
      if (verificationMethod != null) 'verification_method': verificationMethod,
      if (matchScore != null) 'match_score': matchScore,
      if (imagePath != null) 'image_path': imagePath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealLogsCompanion copyWith({
    Value<String>? studentUuid,
    Value<String>? name,
    Value<String>? rollNumber,
    Value<String?>? college,
    Value<String?>? department,
    Value<int?>? year,
    Value<String>? meal,
    Value<String>? date,
    Value<DateTime>? timestamp,
    Value<String>? verificationMethod,
    Value<double?>? matchScore,
    Value<String?>? imagePath,
    Value<int>? rowid,
  }) {
    return MealLogsCompanion(
      studentUuid: studentUuid ?? this.studentUuid,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      college: college ?? this.college,
      department: department ?? this.department,
      year: year ?? this.year,
      meal: meal ?? this.meal,
      date: date ?? this.date,
      timestamp: timestamp ?? this.timestamp,
      verificationMethod: verificationMethod ?? this.verificationMethod,
      matchScore: matchScore ?? this.matchScore,
      imagePath: imagePath ?? this.imagePath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (studentUuid.present) {
      map['student_uuid'] = Variable<String>(studentUuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rollNumber.present) {
      map['roll_number'] = Variable<String>(rollNumber.value);
    }
    if (college.present) {
      map['college'] = Variable<String>(college.value);
    }
    if (department.present) {
      map['department'] = Variable<String>(department.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (meal.present) {
      map['meal'] = Variable<String>(meal.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (verificationMethod.present) {
      map['verification_method'] = Variable<String>(verificationMethod.value);
    }
    if (matchScore.present) {
      map['match_score'] = Variable<double>(matchScore.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogsCompanion(')
          ..write('studentUuid: $studentUuid, ')
          ..write('name: $name, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('college: $college, ')
          ..write('department: $department, ')
          ..write('year: $year, ')
          ..write('meal: $meal, ')
          ..write('date: $date, ')
          ..write('timestamp: $timestamp, ')
          ..write('verificationMethod: $verificationMethod, ')
          ..write('matchScore: $matchScore, ')
          ..write('imagePath: $imagePath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StudentsTable students = $StudentsTable(this);
  late final $MealLogsTable mealLogs = $MealLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [students, mealLogs];
}

typedef $$StudentsTableCreateCompanionBuilder = StudentsCompanion Function({
  Value<int> id,
  required String studentUuid,
  required String name,
  required String rollNumber,
  Value<String?> college,
  Value<String?> department,
  Value<int?> year,
  Value<String?> imagePath,
  Value<String?> embedding,
  Value<DateTime> createdAt,
});
typedef $$StudentsTableUpdateCompanionBuilder = StudentsCompanion Function({
  Value<int> id,
  Value<String> studentUuid,
  Value<String> name,
  Value<String> rollNumber,
  Value<String?> college,
  Value<String?> department,
  Value<int?> year,
  Value<String?> imagePath,
  Value<String?> embedding,
  Value<DateTime> createdAt,
});

class $$StudentsTableFilterComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentUuid => $composableBuilder(
    column: $table.studentUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get college => $composableBuilder(
    column: $table.college,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudentsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentUuid => $composableBuilder(
    column: $table.studentUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get college => $composableBuilder(
    column: $table.college,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudentsTable> {
  $$StudentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get studentUuid => $composableBuilder(
    column: $table.studentUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get college =>
      $composableBuilder(column: $table.college, builder: (column) => column);

  GeneratedColumn<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StudentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudentsTable,
          Student,
          $$StudentsTableFilterComposer,
          $$StudentsTableOrderingComposer,
          $$StudentsTableAnnotationComposer,
          $$StudentsTableCreateCompanionBuilder,
          $$StudentsTableUpdateCompanionBuilder,
          (Student, BaseReferences<_$AppDatabase, $StudentsTable, Student>),
          Student,
          PrefetchHooks Function()
        > {
  $$StudentsTableTableManager(_$AppDatabase db, $StudentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> studentUuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rollNumber = const Value.absent(),
                Value<String?> college = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> embedding = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StudentsCompanion(
                id: id,
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                department: department,
                year: year,
                imagePath: imagePath,
                embedding: embedding,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String studentUuid,
                required String name,
                required String rollNumber,
                Value<String?> college = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> embedding = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StudentsCompanion.insert(
                id: id,
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                department: department,
                year: year,
                imagePath: imagePath,
                embedding: embedding,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudentsTable, Student>(table),
                  BaseReferences<_$AppDatabase, $StudentsTable, Student>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudentsTable,
      Student,
      $$StudentsTableFilterComposer,
      $$StudentsTableOrderingComposer,
      $$StudentsTableAnnotationComposer,
      $$StudentsTableCreateCompanionBuilder,
      $$StudentsTableUpdateCompanionBuilder,
      (Student, BaseReferences<_$AppDatabase, $StudentsTable, Student>),
      Student,
      PrefetchHooks Function()
    >;
typedef $$MealLogsTableCreateCompanionBuilder = MealLogsCompanion Function({
  required String studentUuid,
  required String name,
  required String rollNumber,
  Value<String?> college,
  Value<String?> department,
  Value<int?> year,
  required String meal,
  required String date,
  required DateTime timestamp,
  Value<String> verificationMethod,
  Value<double?> matchScore,
  Value<String?> imagePath,
  Value<int> rowid,
});
typedef $$MealLogsTableUpdateCompanionBuilder = MealLogsCompanion Function({
  Value<String> studentUuid,
  Value<String> name,
  Value<String> rollNumber,
  Value<String?> college,
  Value<String?> department,
  Value<int?> year,
  Value<String> meal,
  Value<String> date,
  Value<DateTime> timestamp,
  Value<String> verificationMethod,
  Value<double?> matchScore,
  Value<String?> imagePath,
  Value<int> rowid,
});

class $$MealLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get studentUuid => $composableBuilder(
    column: $table.studentUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get college => $composableBuilder(
    column: $table.college,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationMethod => $composableBuilder(
    column: $table.verificationMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get matchScore => $composableBuilder(
    column: $table.matchScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MealLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get studentUuid => $composableBuilder(
    column: $table.studentUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get college => $composableBuilder(
    column: $table.college,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationMethod => $composableBuilder(
    column: $table.verificationMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get matchScore => $composableBuilder(
    column: $table.matchScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get studentUuid => $composableBuilder(
    column: $table.studentUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get rollNumber => $composableBuilder(
    column: $table.rollNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get college =>
      $composableBuilder(column: $table.college, builder: (column) => column);

  GeneratedColumn<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get meal =>
      $composableBuilder(column: $table.meal, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get verificationMethod => $composableBuilder(
    column: $table.verificationMethod,
    builder: (column) => column,
  );

  GeneratedColumn<double> get matchScore => $composableBuilder(
    column: $table.matchScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);
}

class $$MealLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealLogsTable,
          MealLog,
          $$MealLogsTableFilterComposer,
          $$MealLogsTableOrderingComposer,
          $$MealLogsTableAnnotationComposer,
          $$MealLogsTableCreateCompanionBuilder,
          $$MealLogsTableUpdateCompanionBuilder,
          (MealLog, BaseReferences<_$AppDatabase, $MealLogsTable, MealLog>),
          MealLog,
          PrefetchHooks Function()
        > {
  $$MealLogsTableTableManager(_$AppDatabase db, $MealLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> studentUuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rollNumber = const Value.absent(),
                Value<String?> college = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String> meal = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> verificationMethod = const Value.absent(),
                Value<double?> matchScore = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion(
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                department: department,
                year: year,
                meal: meal,
                date: date,
                timestamp: timestamp,
                verificationMethod: verificationMethod,
                matchScore: matchScore,
                imagePath: imagePath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String studentUuid,
                required String name,
                required String rollNumber,
                Value<String?> college = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<int?> year = const Value.absent(),
                required String meal,
                required String date,
                required DateTime timestamp,
                Value<String> verificationMethod = const Value.absent(),
                Value<double?> matchScore = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion.insert(
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                department: department,
                year: year,
                meal: meal,
                date: date,
                timestamp: timestamp,
                verificationMethod: verificationMethod,
                matchScore: matchScore,
                imagePath: imagePath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealLogsTable, MealLog>(table),
                  BaseReferences<_$AppDatabase, $MealLogsTable, MealLog>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MealLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealLogsTable,
      MealLog,
      $$MealLogsTableFilterComposer,
      $$MealLogsTableOrderingComposer,
      $$MealLogsTableAnnotationComposer,
      $$MealLogsTableCreateCompanionBuilder,
      $$MealLogsTableUpdateCompanionBuilder,
      (MealLog, BaseReferences<_$AppDatabase, $MealLogsTable, MealLog>),
      MealLog,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StudentsTableTableManager get students =>
      $$StudentsTableTableManager(_db, _db.students);
  $$MealLogsTableTableManager get mealLogs =>
      $$MealLogsTableTableManager(_db, _db.mealLogs);
}
