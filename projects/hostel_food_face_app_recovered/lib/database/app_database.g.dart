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
  static const VerificationMeta _hostelCodeMeta = const VerificationMeta(
    'hostelCode',
  );
  @override
  late final GeneratedColumn<String> hostelCode = GeneratedColumn<String>(
    'hostel_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hostelIdMeta = const VerificationMeta(
    'hostelId',
  );
  @override
  late final GeneratedColumn<int> hostelId = GeneratedColumn<int>(
    'hostel_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roomNumberMeta = const VerificationMeta(
    'roomNumber',
  );
  @override
  late final GeneratedColumn<String> roomNumber = GeneratedColumn<String>(
    'room_number',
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
  static const VerificationMeta _academicYearMeta = const VerificationMeta(
    'academicYear',
  );
  @override
  late final GeneratedColumn<String> academicYear = GeneratedColumn<String>(
    'academic_year',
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
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    hostelCode,
    hostelId,
    roomNumber,
    department,
    academicYear,
    year,
    embedding,
    isActive,
    updatedAt,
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
    if (data.containsKey('hostel_code')) {
      context.handle(
        _hostelCodeMeta,
        hostelCode.isAcceptableOrUnknown(data['hostel_code']!, _hostelCodeMeta),
      );
    }
    if (data.containsKey('hostel_id')) {
      context.handle(
        _hostelIdMeta,
        hostelId.isAcceptableOrUnknown(data['hostel_id']!, _hostelIdMeta),
      );
    }
    if (data.containsKey('room_number')) {
      context.handle(
        _roomNumberMeta,
        roomNumber.isAcceptableOrUnknown(data['room_number']!, _roomNumberMeta),
      );
    }
    if (data.containsKey('department')) {
      context.handle(
        _departmentMeta,
        department.isAcceptableOrUnknown(data['department']!, _departmentMeta),
      );
    }
    if (data.containsKey('academic_year')) {
      context.handle(
        _academicYearMeta,
        academicYear.isAcceptableOrUnknown(
          data['academic_year']!,
          _academicYearMeta,
        ),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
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
      hostelCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hostel_code'],
      ),
      hostelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hostel_id'],
      ),
      roomNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}room_number'],
      ),
      department: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}department'],
      ),
      academicYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}academic_year'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}embedding'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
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
  final String? hostelCode;
  final int? hostelId;
  final String? roomNumber;
  final String? department;
  final String? academicYear;
  final int? year;
  final String? embedding;
  final bool isActive;
  final DateTime updatedAt;
  final DateTime createdAt;
  const Student({
    required this.id,
    required this.studentUuid,
    required this.name,
    required this.rollNumber,
    this.college,
    this.hostelCode,
    this.hostelId,
    this.roomNumber,
    this.department,
    this.academicYear,
    this.year,
    this.embedding,
    required this.isActive,
    required this.updatedAt,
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
    if (!nullToAbsent || hostelCode != null) {
      map['hostel_code'] = Variable<String>(hostelCode);
    }
    if (!nullToAbsent || hostelId != null) {
      map['hostel_id'] = Variable<int>(hostelId);
    }
    if (!nullToAbsent || roomNumber != null) {
      map['room_number'] = Variable<String>(roomNumber);
    }
    if (!nullToAbsent || department != null) {
      map['department'] = Variable<String>(department);
    }
    if (!nullToAbsent || academicYear != null) {
      map['academic_year'] = Variable<String>(academicYear);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || embedding != null) {
      map['embedding'] = Variable<String>(embedding);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['updated_at'] = Variable<DateTime>(updatedAt);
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
      hostelCode: hostelCode == null && nullToAbsent
          ? const Value.absent()
          : Value(hostelCode),
      hostelId: hostelId == null && nullToAbsent
          ? const Value.absent()
          : Value(hostelId),
      roomNumber: roomNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(roomNumber),
      department: department == null && nullToAbsent
          ? const Value.absent()
          : Value(department),
      academicYear: academicYear == null && nullToAbsent
          ? const Value.absent()
          : Value(academicYear),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      embedding: embedding == null && nullToAbsent
          ? const Value.absent()
          : Value(embedding),
      isActive: Value(isActive),
      updatedAt: Value(updatedAt),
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
      hostelCode: serializer.fromJson<String?>(json['hostelCode']),
      hostelId: serializer.fromJson<int?>(json['hostelId']),
      roomNumber: serializer.fromJson<String?>(json['roomNumber']),
      department: serializer.fromJson<String?>(json['department']),
      academicYear: serializer.fromJson<String?>(json['academicYear']),
      year: serializer.fromJson<int?>(json['year']),
      embedding: serializer.fromJson<String?>(json['embedding']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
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
      'hostelCode': serializer.toJson<String?>(hostelCode),
      'hostelId': serializer.toJson<int?>(hostelId),
      'roomNumber': serializer.toJson<String?>(roomNumber),
      'department': serializer.toJson<String?>(department),
      'academicYear': serializer.toJson<String?>(academicYear),
      'year': serializer.toJson<int?>(year),
      'embedding': serializer.toJson<String?>(embedding),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Student copyWith({
    int? id,
    String? studentUuid,
    String? name,
    String? rollNumber,
    Value<String?> college = const Value.absent(),
    Value<String?> hostelCode = const Value.absent(),
    Value<int?> hostelId = const Value.absent(),
    Value<String?> roomNumber = const Value.absent(),
    Value<String?> department = const Value.absent(),
    Value<String?> academicYear = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> embedding = const Value.absent(),
    bool? isActive,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => Student(
    id: id ?? this.id,
    studentUuid: studentUuid ?? this.studentUuid,
    name: name ?? this.name,
    rollNumber: rollNumber ?? this.rollNumber,
    college: college.present ? college.value : this.college,
    hostelCode: hostelCode.present ? hostelCode.value : this.hostelCode,
    hostelId: hostelId.present ? hostelId.value : this.hostelId,
    roomNumber: roomNumber.present ? roomNumber.value : this.roomNumber,
    department: department.present ? department.value : this.department,
    academicYear: academicYear.present ? academicYear.value : this.academicYear,
    year: year.present ? year.value : this.year,
    embedding: embedding.present ? embedding.value : this.embedding,
    isActive: isActive ?? this.isActive,
    updatedAt: updatedAt ?? this.updatedAt,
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
      hostelCode: data.hostelCode.present
          ? data.hostelCode.value
          : this.hostelCode,
      hostelId: data.hostelId.present ? data.hostelId.value : this.hostelId,
      roomNumber: data.roomNumber.present
          ? data.roomNumber.value
          : this.roomNumber,
      department: data.department.present
          ? data.department.value
          : this.department,
      academicYear: data.academicYear.present
          ? data.academicYear.value
          : this.academicYear,
      year: data.year.present ? data.year.value : this.year,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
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
          ..write('hostelCode: $hostelCode, ')
          ..write('hostelId: $hostelId, ')
          ..write('roomNumber: $roomNumber, ')
          ..write('department: $department, ')
          ..write('academicYear: $academicYear, ')
          ..write('year: $year, ')
          ..write('embedding: $embedding, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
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
    hostelCode,
    hostelId,
    roomNumber,
    department,
    academicYear,
    year,
    embedding,
    isActive,
    updatedAt,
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
          other.hostelCode == this.hostelCode &&
          other.hostelId == this.hostelId &&
          other.roomNumber == this.roomNumber &&
          other.department == this.department &&
          other.academicYear == this.academicYear &&
          other.year == this.year &&
          other.embedding == this.embedding &&
          other.isActive == this.isActive &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class StudentsCompanion extends UpdateCompanion<Student> {
  final Value<int> id;
  final Value<String> studentUuid;
  final Value<String> name;
  final Value<String> rollNumber;
  final Value<String?> college;
  final Value<String?> hostelCode;
  final Value<int?> hostelId;
  final Value<String?> roomNumber;
  final Value<String?> department;
  final Value<String?> academicYear;
  final Value<int?> year;
  final Value<String?> embedding;
  final Value<bool> isActive;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  const StudentsCompanion({
    this.id = const Value.absent(),
    this.studentUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.rollNumber = const Value.absent(),
    this.college = const Value.absent(),
    this.hostelCode = const Value.absent(),
    this.hostelId = const Value.absent(),
    this.roomNumber = const Value.absent(),
    this.department = const Value.absent(),
    this.academicYear = const Value.absent(),
    this.year = const Value.absent(),
    this.embedding = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StudentsCompanion.insert({
    this.id = const Value.absent(),
    required String studentUuid,
    required String name,
    required String rollNumber,
    this.college = const Value.absent(),
    this.hostelCode = const Value.absent(),
    this.hostelId = const Value.absent(),
    this.roomNumber = const Value.absent(),
    this.department = const Value.absent(),
    this.academicYear = const Value.absent(),
    this.year = const Value.absent(),
    this.embedding = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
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
    Expression<String>? hostelCode,
    Expression<int>? hostelId,
    Expression<String>? roomNumber,
    Expression<String>? department,
    Expression<String>? academicYear,
    Expression<int>? year,
    Expression<String>? embedding,
    Expression<bool>? isActive,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentUuid != null) 'student_uuid': studentUuid,
      if (name != null) 'name': name,
      if (rollNumber != null) 'roll_number': rollNumber,
      if (college != null) 'college': college,
      if (hostelCode != null) 'hostel_code': hostelCode,
      if (hostelId != null) 'hostel_id': hostelId,
      if (roomNumber != null) 'room_number': roomNumber,
      if (department != null) 'department': department,
      if (academicYear != null) 'academic_year': academicYear,
      if (year != null) 'year': year,
      if (embedding != null) 'embedding': embedding,
      if (isActive != null) 'is_active': isActive,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StudentsCompanion copyWith({
    Value<int>? id,
    Value<String>? studentUuid,
    Value<String>? name,
    Value<String>? rollNumber,
    Value<String?>? college,
    Value<String?>? hostelCode,
    Value<int?>? hostelId,
    Value<String?>? roomNumber,
    Value<String?>? department,
    Value<String?>? academicYear,
    Value<int?>? year,
    Value<String?>? embedding,
    Value<bool>? isActive,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
  }) {
    return StudentsCompanion(
      id: id ?? this.id,
      studentUuid: studentUuid ?? this.studentUuid,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      college: college ?? this.college,
      hostelCode: hostelCode ?? this.hostelCode,
      hostelId: hostelId ?? this.hostelId,
      roomNumber: roomNumber ?? this.roomNumber,
      department: department ?? this.department,
      academicYear: academicYear ?? this.academicYear,
      year: year ?? this.year,
      embedding: embedding ?? this.embedding,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (hostelCode.present) {
      map['hostel_code'] = Variable<String>(hostelCode.value);
    }
    if (hostelId.present) {
      map['hostel_id'] = Variable<int>(hostelId.value);
    }
    if (roomNumber.present) {
      map['room_number'] = Variable<String>(roomNumber.value);
    }
    if (department.present) {
      map['department'] = Variable<String>(department.value);
    }
    if (academicYear.present) {
      map['academic_year'] = Variable<String>(academicYear.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<String>(embedding.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
          ..write('hostelCode: $hostelCode, ')
          ..write('hostelId: $hostelId, ')
          ..write('roomNumber: $roomNumber, ')
          ..write('department: $department, ')
          ..write('academicYear: $academicYear, ')
          ..write('year: $year, ')
          ..write('embedding: $embedding, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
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
  static const VerificationMeta _attendanceUuidMeta = const VerificationMeta(
    'attendanceUuid',
  );
  @override
  late final GeneratedColumn<String> attendanceUuid = GeneratedColumn<String>(
    'attendance_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _hostelCodeMeta = const VerificationMeta(
    'hostelCode',
  );
  @override
  late final GeneratedColumn<String> hostelCode = GeneratedColumn<String>(
    'hostel_code',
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
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    attendanceUuid,
    studentUuid,
    name,
    rollNumber,
    college,
    hostelCode,
    department,
    year,
    meal,
    date,
    timestamp,
    verificationMethod,
    matchScore,
    isSynced,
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
    if (data.containsKey('attendance_uuid')) {
      context.handle(
        _attendanceUuidMeta,
        attendanceUuid.isAcceptableOrUnknown(
          data['attendance_uuid']!,
          _attendanceUuidMeta,
        ),
      );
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
    if (data.containsKey('hostel_code')) {
      context.handle(
        _hostelCodeMeta,
        hostelCode.isAcceptableOrUnknown(data['hostel_code']!, _hostelCodeMeta),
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
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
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
      attendanceUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attendance_uuid'],
      ),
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
      hostelCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hostel_code'],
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
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $MealLogsTable createAlias(String alias) {
    return $MealLogsTable(attachedDatabase, alias);
  }
}

class MealLog extends DataClass implements Insertable<MealLog> {
  final String? attendanceUuid;
  final String studentUuid;
  final String name;
  final String rollNumber;
  final String? college;
  final String? hostelCode;
  final String? department;
  final int? year;
  final String meal;
  final String date;
  final DateTime timestamp;
  final String verificationMethod;
  final double? matchScore;
  final bool isSynced;
  const MealLog({
    this.attendanceUuid,
    required this.studentUuid,
    required this.name,
    required this.rollNumber,
    this.college,
    this.hostelCode,
    this.department,
    this.year,
    required this.meal,
    required this.date,
    required this.timestamp,
    required this.verificationMethod,
    this.matchScore,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || attendanceUuid != null) {
      map['attendance_uuid'] = Variable<String>(attendanceUuid);
    }
    map['student_uuid'] = Variable<String>(studentUuid);
    map['name'] = Variable<String>(name);
    map['roll_number'] = Variable<String>(rollNumber);
    if (!nullToAbsent || college != null) {
      map['college'] = Variable<String>(college);
    }
    if (!nullToAbsent || hostelCode != null) {
      map['hostel_code'] = Variable<String>(hostelCode);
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
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  MealLogsCompanion toCompanion(bool nullToAbsent) {
    return MealLogsCompanion(
      attendanceUuid: attendanceUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(attendanceUuid),
      studentUuid: Value(studentUuid),
      name: Value(name),
      rollNumber: Value(rollNumber),
      college: college == null && nullToAbsent
          ? const Value.absent()
          : Value(college),
      hostelCode: hostelCode == null && nullToAbsent
          ? const Value.absent()
          : Value(hostelCode),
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
      isSynced: Value(isSynced),
    );
  }

  factory MealLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLog(
      attendanceUuid: serializer.fromJson<String?>(json['attendanceUuid']),
      studentUuid: serializer.fromJson<String>(json['studentUuid']),
      name: serializer.fromJson<String>(json['name']),
      rollNumber: serializer.fromJson<String>(json['rollNumber']),
      college: serializer.fromJson<String?>(json['college']),
      hostelCode: serializer.fromJson<String?>(json['hostelCode']),
      department: serializer.fromJson<String?>(json['department']),
      year: serializer.fromJson<int?>(json['year']),
      meal: serializer.fromJson<String>(json['meal']),
      date: serializer.fromJson<String>(json['date']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      verificationMethod: serializer.fromJson<String>(
        json['verificationMethod'],
      ),
      matchScore: serializer.fromJson<double?>(json['matchScore']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attendanceUuid': serializer.toJson<String?>(attendanceUuid),
      'studentUuid': serializer.toJson<String>(studentUuid),
      'name': serializer.toJson<String>(name),
      'rollNumber': serializer.toJson<String>(rollNumber),
      'college': serializer.toJson<String?>(college),
      'hostelCode': serializer.toJson<String?>(hostelCode),
      'department': serializer.toJson<String?>(department),
      'year': serializer.toJson<int?>(year),
      'meal': serializer.toJson<String>(meal),
      'date': serializer.toJson<String>(date),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'verificationMethod': serializer.toJson<String>(verificationMethod),
      'matchScore': serializer.toJson<double?>(matchScore),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  MealLog copyWith({
    Value<String?> attendanceUuid = const Value.absent(),
    String? studentUuid,
    String? name,
    String? rollNumber,
    Value<String?> college = const Value.absent(),
    Value<String?> hostelCode = const Value.absent(),
    Value<String?> department = const Value.absent(),
    Value<int?> year = const Value.absent(),
    String? meal,
    String? date,
    DateTime? timestamp,
    String? verificationMethod,
    Value<double?> matchScore = const Value.absent(),
    bool? isSynced,
  }) => MealLog(
    attendanceUuid: attendanceUuid.present
        ? attendanceUuid.value
        : this.attendanceUuid,
    studentUuid: studentUuid ?? this.studentUuid,
    name: name ?? this.name,
    rollNumber: rollNumber ?? this.rollNumber,
    college: college.present ? college.value : this.college,
    hostelCode: hostelCode.present ? hostelCode.value : this.hostelCode,
    department: department.present ? department.value : this.department,
    year: year.present ? year.value : this.year,
    meal: meal ?? this.meal,
    date: date ?? this.date,
    timestamp: timestamp ?? this.timestamp,
    verificationMethod: verificationMethod ?? this.verificationMethod,
    matchScore: matchScore.present ? matchScore.value : this.matchScore,
    isSynced: isSynced ?? this.isSynced,
  );
  MealLog copyWithCompanion(MealLogsCompanion data) {
    return MealLog(
      attendanceUuid: data.attendanceUuid.present
          ? data.attendanceUuid.value
          : this.attendanceUuid,
      studentUuid: data.studentUuid.present
          ? data.studentUuid.value
          : this.studentUuid,
      name: data.name.present ? data.name.value : this.name,
      rollNumber: data.rollNumber.present
          ? data.rollNumber.value
          : this.rollNumber,
      college: data.college.present ? data.college.value : this.college,
      hostelCode: data.hostelCode.present
          ? data.hostelCode.value
          : this.hostelCode,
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
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLog(')
          ..write('attendanceUuid: $attendanceUuid, ')
          ..write('studentUuid: $studentUuid, ')
          ..write('name: $name, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('college: $college, ')
          ..write('hostelCode: $hostelCode, ')
          ..write('department: $department, ')
          ..write('year: $year, ')
          ..write('meal: $meal, ')
          ..write('date: $date, ')
          ..write('timestamp: $timestamp, ')
          ..write('verificationMethod: $verificationMethod, ')
          ..write('matchScore: $matchScore, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    attendanceUuid,
    studentUuid,
    name,
    rollNumber,
    college,
    hostelCode,
    department,
    year,
    meal,
    date,
    timestamp,
    verificationMethod,
    matchScore,
    isSynced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLog &&
          other.attendanceUuid == this.attendanceUuid &&
          other.studentUuid == this.studentUuid &&
          other.name == this.name &&
          other.rollNumber == this.rollNumber &&
          other.college == this.college &&
          other.hostelCode == this.hostelCode &&
          other.department == this.department &&
          other.year == this.year &&
          other.meal == this.meal &&
          other.date == this.date &&
          other.timestamp == this.timestamp &&
          other.verificationMethod == this.verificationMethod &&
          other.matchScore == this.matchScore &&
          other.isSynced == this.isSynced);
}

class MealLogsCompanion extends UpdateCompanion<MealLog> {
  final Value<String?> attendanceUuid;
  final Value<String> studentUuid;
  final Value<String> name;
  final Value<String> rollNumber;
  final Value<String?> college;
  final Value<String?> hostelCode;
  final Value<String?> department;
  final Value<int?> year;
  final Value<String> meal;
  final Value<String> date;
  final Value<DateTime> timestamp;
  final Value<String> verificationMethod;
  final Value<double?> matchScore;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const MealLogsCompanion({
    this.attendanceUuid = const Value.absent(),
    this.studentUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.rollNumber = const Value.absent(),
    this.college = const Value.absent(),
    this.hostelCode = const Value.absent(),
    this.department = const Value.absent(),
    this.year = const Value.absent(),
    this.meal = const Value.absent(),
    this.date = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.verificationMethod = const Value.absent(),
    this.matchScore = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealLogsCompanion.insert({
    this.attendanceUuid = const Value.absent(),
    required String studentUuid,
    required String name,
    required String rollNumber,
    this.college = const Value.absent(),
    this.hostelCode = const Value.absent(),
    this.department = const Value.absent(),
    this.year = const Value.absent(),
    required String meal,
    required String date,
    required DateTime timestamp,
    this.verificationMethod = const Value.absent(),
    this.matchScore = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : studentUuid = Value(studentUuid),
       name = Value(name),
       rollNumber = Value(rollNumber),
       meal = Value(meal),
       date = Value(date),
       timestamp = Value(timestamp);
  static Insertable<MealLog> custom({
    Expression<String>? attendanceUuid,
    Expression<String>? studentUuid,
    Expression<String>? name,
    Expression<String>? rollNumber,
    Expression<String>? college,
    Expression<String>? hostelCode,
    Expression<String>? department,
    Expression<int>? year,
    Expression<String>? meal,
    Expression<String>? date,
    Expression<DateTime>? timestamp,
    Expression<String>? verificationMethod,
    Expression<double>? matchScore,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attendanceUuid != null) 'attendance_uuid': attendanceUuid,
      if (studentUuid != null) 'student_uuid': studentUuid,
      if (name != null) 'name': name,
      if (rollNumber != null) 'roll_number': rollNumber,
      if (college != null) 'college': college,
      if (hostelCode != null) 'hostel_code': hostelCode,
      if (department != null) 'department': department,
      if (year != null) 'year': year,
      if (meal != null) 'meal': meal,
      if (date != null) 'date': date,
      if (timestamp != null) 'timestamp': timestamp,
      if (verificationMethod != null) 'verification_method': verificationMethod,
      if (matchScore != null) 'match_score': matchScore,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealLogsCompanion copyWith({
    Value<String?>? attendanceUuid,
    Value<String>? studentUuid,
    Value<String>? name,
    Value<String>? rollNumber,
    Value<String?>? college,
    Value<String?>? hostelCode,
    Value<String?>? department,
    Value<int?>? year,
    Value<String>? meal,
    Value<String>? date,
    Value<DateTime>? timestamp,
    Value<String>? verificationMethod,
    Value<double?>? matchScore,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return MealLogsCompanion(
      attendanceUuid: attendanceUuid ?? this.attendanceUuid,
      studentUuid: studentUuid ?? this.studentUuid,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      college: college ?? this.college,
      hostelCode: hostelCode ?? this.hostelCode,
      department: department ?? this.department,
      year: year ?? this.year,
      meal: meal ?? this.meal,
      date: date ?? this.date,
      timestamp: timestamp ?? this.timestamp,
      verificationMethod: verificationMethod ?? this.verificationMethod,
      matchScore: matchScore ?? this.matchScore,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attendanceUuid.present) {
      map['attendance_uuid'] = Variable<String>(attendanceUuid.value);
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
    if (hostelCode.present) {
      map['hostel_code'] = Variable<String>(hostelCode.value);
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
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogsCompanion(')
          ..write('attendanceUuid: $attendanceUuid, ')
          ..write('studentUuid: $studentUuid, ')
          ..write('name: $name, ')
          ..write('rollNumber: $rollNumber, ')
          ..write('college: $college, ')
          ..write('hostelCode: $hostelCode, ')
          ..write('department: $department, ')
          ..write('year: $year, ')
          ..write('meal: $meal, ')
          ..write('date: $date, ')
          ..write('timestamp: $timestamp, ')
          ..write('verificationMethod: $verificationMethod, ')
          ..write('matchScore: $matchScore, ')
          ..write('isSynced: $isSynced, ')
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
  Value<String?> hostelCode,
  Value<int?> hostelId,
  Value<String?> roomNumber,
  Value<String?> department,
  Value<String?> academicYear,
  Value<int?> year,
  Value<String?> embedding,
  Value<bool> isActive,
  Value<DateTime> updatedAt,
  Value<DateTime> createdAt,
});
typedef $$StudentsTableUpdateCompanionBuilder = StudentsCompanion Function({
  Value<int> id,
  Value<String> studentUuid,
  Value<String> name,
  Value<String> rollNumber,
  Value<String?> college,
  Value<String?> hostelCode,
  Value<int?> hostelId,
  Value<String?> roomNumber,
  Value<String?> department,
  Value<String?> academicYear,
  Value<int?> year,
  Value<String?> embedding,
  Value<bool> isActive,
  Value<DateTime> updatedAt,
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

  ColumnFilters<String> get hostelCode => $composableBuilder(
    column: $table.hostelCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hostelId => $composableBuilder(
    column: $table.hostelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roomNumber => $composableBuilder(
    column: $table.roomNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get academicYear => $composableBuilder(
    column: $table.academicYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  ColumnOrderings<String> get hostelCode => $composableBuilder(
    column: $table.hostelCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hostelId => $composableBuilder(
    column: $table.hostelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roomNumber => $composableBuilder(
    column: $table.roomNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get academicYear => $composableBuilder(
    column: $table.academicYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  GeneratedColumn<String> get hostelCode => $composableBuilder(
    column: $table.hostelCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hostelId =>
      $composableBuilder(column: $table.hostelId, builder: (column) => column);

  GeneratedColumn<String> get roomNumber => $composableBuilder(
    column: $table.roomNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get department => $composableBuilder(
    column: $table.department,
    builder: (column) => column,
  );

  GeneratedColumn<String> get academicYear => $composableBuilder(
    column: $table.academicYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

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
                Value<String?> hostelCode = const Value.absent(),
                Value<int?> hostelId = const Value.absent(),
                Value<String?> roomNumber = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<String?> academicYear = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> embedding = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StudentsCompanion(
                id: id,
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                hostelCode: hostelCode,
                hostelId: hostelId,
                roomNumber: roomNumber,
                department: department,
                academicYear: academicYear,
                year: year,
                embedding: embedding,
                isActive: isActive,
                updatedAt: updatedAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String studentUuid,
                required String name,
                required String rollNumber,
                Value<String?> college = const Value.absent(),
                Value<String?> hostelCode = const Value.absent(),
                Value<int?> hostelId = const Value.absent(),
                Value<String?> roomNumber = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<String?> academicYear = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> embedding = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StudentsCompanion.insert(
                id: id,
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                hostelCode: hostelCode,
                hostelId: hostelId,
                roomNumber: roomNumber,
                department: department,
                academicYear: academicYear,
                year: year,
                embedding: embedding,
                isActive: isActive,
                updatedAt: updatedAt,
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
  Value<String?> attendanceUuid,
  required String studentUuid,
  required String name,
  required String rollNumber,
  Value<String?> college,
  Value<String?> hostelCode,
  Value<String?> department,
  Value<int?> year,
  required String meal,
  required String date,
  required DateTime timestamp,
  Value<String> verificationMethod,
  Value<double?> matchScore,
  Value<bool> isSynced,
  Value<int> rowid,
});
typedef $$MealLogsTableUpdateCompanionBuilder = MealLogsCompanion Function({
  Value<String?> attendanceUuid,
  Value<String> studentUuid,
  Value<String> name,
  Value<String> rollNumber,
  Value<String?> college,
  Value<String?> hostelCode,
  Value<String?> department,
  Value<int?> year,
  Value<String> meal,
  Value<String> date,
  Value<DateTime> timestamp,
  Value<String> verificationMethod,
  Value<double?> matchScore,
  Value<bool> isSynced,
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
  ColumnFilters<String> get attendanceUuid => $composableBuilder(
    column: $table.attendanceUuid,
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

  ColumnFilters<String> get hostelCode => $composableBuilder(
    column: $table.hostelCode,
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

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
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
  ColumnOrderings<String> get attendanceUuid => $composableBuilder(
    column: $table.attendanceUuid,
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

  ColumnOrderings<String> get hostelCode => $composableBuilder(
    column: $table.hostelCode,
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

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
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
  GeneratedColumn<String> get attendanceUuid => $composableBuilder(
    column: $table.attendanceUuid,
    builder: (column) => column,
  );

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

  GeneratedColumn<String> get hostelCode => $composableBuilder(
    column: $table.hostelCode,
    builder: (column) => column,
  );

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

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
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
                Value<String?> attendanceUuid = const Value.absent(),
                Value<String> studentUuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rollNumber = const Value.absent(),
                Value<String?> college = const Value.absent(),
                Value<String?> hostelCode = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String> meal = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> verificationMethod = const Value.absent(),
                Value<double?> matchScore = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion(
                attendanceUuid: attendanceUuid,
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                hostelCode: hostelCode,
                department: department,
                year: year,
                meal: meal,
                date: date,
                timestamp: timestamp,
                verificationMethod: verificationMethod,
                matchScore: matchScore,
                isSynced: isSynced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> attendanceUuid = const Value.absent(),
                required String studentUuid,
                required String name,
                required String rollNumber,
                Value<String?> college = const Value.absent(),
                Value<String?> hostelCode = const Value.absent(),
                Value<String?> department = const Value.absent(),
                Value<int?> year = const Value.absent(),
                required String meal,
                required String date,
                required DateTime timestamp,
                Value<String> verificationMethod = const Value.absent(),
                Value<double?> matchScore = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealLogsCompanion.insert(
                attendanceUuid: attendanceUuid,
                studentUuid: studentUuid,
                name: name,
                rollNumber: rollNumber,
                college: college,
                hostelCode: hostelCode,
                department: department,
                year: year,
                meal: meal,
                date: date,
                timestamp: timestamp,
                verificationMethod: verificationMethod,
                matchScore: matchScore,
                isSynced: isSynced,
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
