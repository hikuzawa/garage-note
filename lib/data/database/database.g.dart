// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $VehiclesTable extends Vehicles with TableInfo<$VehiclesTable, Vehicle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<VehicleKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<VehicleKind>($VehiclesTable.$converterkind);
  static const VerificationMeta _makerMeta = const VerificationMeta('maker');
  @override
  late final GeneratedColumn<String> maker = GeneratedColumn<String>(
    'maker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelCodeMeta = const VerificationMeta(
    'modelCode',
  );
  @override
  late final GeneratedColumn<String> modelCode = GeneratedColumn<String>(
    'model_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catalogMakerIdMeta = const VerificationMeta(
    'catalogMakerId',
  );
  @override
  late final GeneratedColumn<String> catalogMakerId = GeneratedColumn<String>(
    'catalog_maker_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _generationCodeMeta = const VerificationMeta(
    'generationCode',
  );
  @override
  late final GeneratedColumn<String> generationCode = GeneratedColumn<String>(
    'generation_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _generationPhaseMeta = const VerificationMeta(
    'generationPhase',
  );
  @override
  late final GeneratedColumn<String> generationPhase = GeneratedColumn<String>(
    'generation_phase',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelYearMeta = const VerificationMeta(
    'modelYear',
  );
  @override
  late final GeneratedColumn<int> modelYear = GeneratedColumn<int>(
    'model_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstRegistrationDateMeta =
      const VerificationMeta('firstRegistrationDate');
  @override
  late final GeneratedColumn<DateTime> firstRegistrationDate =
      GeneratedColumn<DateTime>(
        'first_registration_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _displacementCcMeta = const VerificationMeta(
    'displacementCc',
  );
  @override
  late final GeneratedColumn<int> displacementCc = GeneratedColumn<int>(
    'displacement_cc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCargoMeta = const VerificationMeta(
    'isCargo',
  );
  @override
  late final GeneratedColumn<bool> isCargo = GeneratedColumn<bool>(
    'is_cargo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_cargo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _plateRegionMeta = const VerificationMeta(
    'plateRegion',
  );
  @override
  late final GeneratedColumn<String> plateRegion = GeneratedColumn<String>(
    'plate_region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plateClassMeta = const VerificationMeta(
    'plateClass',
  );
  @override
  late final GeneratedColumn<String> plateClass = GeneratedColumn<String>(
    'plate_class',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plateKanaMeta = const VerificationMeta(
    'plateKana',
  );
  @override
  late final GeneratedColumn<String> plateKana = GeneratedColumn<String>(
    'plate_kana',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plateNumberMeta = const VerificationMeta(
    'plateNumber',
  );
  @override
  late final GeneratedColumn<String> plateNumber = GeneratedColumn<String>(
    'plate_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FuelType, String> fuelType =
      GeneratedColumn<String>(
        'fuel_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('regular'),
      ).withConverter<FuelType>($VehiclesTable.$converterfuelType);
  static const VerificationMeta _tankCapacityLMeta = const VerificationMeta(
    'tankCapacityL',
  );
  @override
  late final GeneratedColumn<double> tankCapacityL = GeneratedColumn<double>(
    'tank_capacity_l',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
    'purchase_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseOdometerKmMeta =
      const VerificationMeta('purchaseOdometerKm');
  @override
  late final GeneratedColumn<double> purchaseOdometerKm =
      GeneratedColumn<double>(
        'purchase_odometer_km',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _purchasePriceMeta = const VerificationMeta(
    'purchasePrice',
  );
  @override
  late final GeneratedColumn<int> purchasePrice = GeneratedColumn<int>(
    'purchase_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentOdometerKmMeta = const VerificationMeta(
    'currentOdometerKm',
  );
  @override
  late final GeneratedColumn<double> currentOdometerKm =
      GeneratedColumn<double>(
        'current_odometer_km',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isSevereConditionMeta = const VerificationMeta(
    'isSevereCondition',
  );
  @override
  late final GeneratedColumn<bool> isSevereCondition = GeneratedColumn<bool>(
    'is_severe_condition',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_severe_condition" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    kind,
    maker,
    model,
    grade,
    modelCode,
    catalogMakerId,
    generationCode,
    generationPhase,
    modelYear,
    firstRegistrationDate,
    displacementCc,
    isCargo,
    plateRegion,
    plateClass,
    plateKana,
    plateNumber,
    color,
    fuelType,
    tankCapacityL,
    purchaseDate,
    purchaseOdometerKm,
    purchasePrice,
    currentOdometerKm,
    photoPath,
    isArchived,
    isSevereCondition,
    sortOrder,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vehicle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('maker')) {
      context.handle(
        _makerMeta,
        maker.isAcceptableOrUnknown(data['maker']!, _makerMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    if (data.containsKey('model_code')) {
      context.handle(
        _modelCodeMeta,
        modelCode.isAcceptableOrUnknown(data['model_code']!, _modelCodeMeta),
      );
    }
    if (data.containsKey('catalog_maker_id')) {
      context.handle(
        _catalogMakerIdMeta,
        catalogMakerId.isAcceptableOrUnknown(
          data['catalog_maker_id']!,
          _catalogMakerIdMeta,
        ),
      );
    }
    if (data.containsKey('generation_code')) {
      context.handle(
        _generationCodeMeta,
        generationCode.isAcceptableOrUnknown(
          data['generation_code']!,
          _generationCodeMeta,
        ),
      );
    }
    if (data.containsKey('generation_phase')) {
      context.handle(
        _generationPhaseMeta,
        generationPhase.isAcceptableOrUnknown(
          data['generation_phase']!,
          _generationPhaseMeta,
        ),
      );
    }
    if (data.containsKey('model_year')) {
      context.handle(
        _modelYearMeta,
        modelYear.isAcceptableOrUnknown(data['model_year']!, _modelYearMeta),
      );
    }
    if (data.containsKey('first_registration_date')) {
      context.handle(
        _firstRegistrationDateMeta,
        firstRegistrationDate.isAcceptableOrUnknown(
          data['first_registration_date']!,
          _firstRegistrationDateMeta,
        ),
      );
    }
    if (data.containsKey('displacement_cc')) {
      context.handle(
        _displacementCcMeta,
        displacementCc.isAcceptableOrUnknown(
          data['displacement_cc']!,
          _displacementCcMeta,
        ),
      );
    }
    if (data.containsKey('is_cargo')) {
      context.handle(
        _isCargoMeta,
        isCargo.isAcceptableOrUnknown(data['is_cargo']!, _isCargoMeta),
      );
    }
    if (data.containsKey('plate_region')) {
      context.handle(
        _plateRegionMeta,
        plateRegion.isAcceptableOrUnknown(
          data['plate_region']!,
          _plateRegionMeta,
        ),
      );
    }
    if (data.containsKey('plate_class')) {
      context.handle(
        _plateClassMeta,
        plateClass.isAcceptableOrUnknown(data['plate_class']!, _plateClassMeta),
      );
    }
    if (data.containsKey('plate_kana')) {
      context.handle(
        _plateKanaMeta,
        plateKana.isAcceptableOrUnknown(data['plate_kana']!, _plateKanaMeta),
      );
    }
    if (data.containsKey('plate_number')) {
      context.handle(
        _plateNumberMeta,
        plateNumber.isAcceptableOrUnknown(
          data['plate_number']!,
          _plateNumberMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('tank_capacity_l')) {
      context.handle(
        _tankCapacityLMeta,
        tankCapacityL.isAcceptableOrUnknown(
          data['tank_capacity_l']!,
          _tankCapacityLMeta,
        ),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    }
    if (data.containsKey('purchase_odometer_km')) {
      context.handle(
        _purchaseOdometerKmMeta,
        purchaseOdometerKm.isAcceptableOrUnknown(
          data['purchase_odometer_km']!,
          _purchaseOdometerKmMeta,
        ),
      );
    }
    if (data.containsKey('purchase_price')) {
      context.handle(
        _purchasePriceMeta,
        purchasePrice.isAcceptableOrUnknown(
          data['purchase_price']!,
          _purchasePriceMeta,
        ),
      );
    }
    if (data.containsKey('current_odometer_km')) {
      context.handle(
        _currentOdometerKmMeta,
        currentOdometerKm.isAcceptableOrUnknown(
          data['current_odometer_km']!,
          _currentOdometerKmMeta,
        ),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_severe_condition')) {
      context.handle(
        _isSevereConditionMeta,
        isSevereCondition.isAcceptableOrUnknown(
          data['is_severe_condition']!,
          _isSevereConditionMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vehicle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vehicle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $VehiclesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      maker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}maker'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      ),
      modelCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_code'],
      ),
      catalogMakerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_maker_id'],
      ),
      generationCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generation_code'],
      ),
      generationPhase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generation_phase'],
      ),
      modelYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}model_year'],
      ),
      firstRegistrationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_registration_date'],
      ),
      displacementCc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}displacement_cc'],
      ),
      isCargo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_cargo'],
      )!,
      plateRegion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_region'],
      ),
      plateClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_class'],
      ),
      plateKana: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_kana'],
      ),
      plateNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_number'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      fuelType: $VehiclesTable.$converterfuelType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fuel_type'],
        )!,
      ),
      tankCapacityL: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tank_capacity_l'],
      ),
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchase_date'],
      ),
      purchaseOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}purchase_odometer_km'],
      ),
      purchasePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_price'],
      ),
      currentOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_odometer_km'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isSevereCondition: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_severe_condition'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<VehicleKind, String, String> $converterkind =
      const EnumNameConverter<VehicleKind>(VehicleKind.values);
  static JsonTypeConverter2<FuelType, String, String> $converterfuelType =
      const EnumNameConverter<FuelType>(FuelType.values);
}

class Vehicle extends DataClass implements Insertable<Vehicle> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// 愛称。一覧の表示名。
  final String name;
  final VehicleKind kind;
  final String? maker;
  final String? model;
  final String? grade;

  /// 車検証記載の型式（例: `DE3FS`）。パーツ適合の検索精度に効く。
  final String? modelCode;

  /// カタログのメーカー id。カタログを更新したときに結び直すために持つ。
  final String? catalogMakerId;

  /// 世代（型式の系統。例: `DE系(3代目)`）。
  final String? generationCode;

  /// 前期・後期などの区分。**部品はここで変わることが多い。**
  final String? generationPhase;

  /// 年式。初度登録年と一致しないことがあるため別に持つ。
  final int? modelYear;

  /// 初度登録年月（その月の1日として保存）。車検満了日の算出に使う。
  final DateTime? firstRegistrationDate;

  /// 排気量（cc）。二輪は 250cc 以下だと車検が不要なため、周期の判定に使う。
  final int? displacementCc;

  /// 貨物登録か。乗用と車検周期が異なる。
  final bool isCargo;
  final String? plateRegion;
  final String? plateClass;
  final String? plateKana;
  final String? plateNumber;
  final String? color;
  final FuelType fuelType;

  /// タンク容量（L）。給油量の妥当性チェックに使う。
  final double? tankCapacityL;
  final DateTime? purchaseDate;
  final double? purchaseOdometerKm;
  final int? purchasePrice;

  /// 現在の総走行距離。`odometer_readings` の最新値のキャッシュ。
  final double currentOdometerKm;
  final String? photoPath;

  /// 手放した車。記録は残したまま一覧から隠す。
  final bool isArchived;

  /// シビアコンディションでの使用。消耗品の既定間隔を半分にする。
  final bool isSevereCondition;
  final int sortOrder;
  final String? note;
  const Vehicle({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.kind,
    this.maker,
    this.model,
    this.grade,
    this.modelCode,
    this.catalogMakerId,
    this.generationCode,
    this.generationPhase,
    this.modelYear,
    this.firstRegistrationDate,
    this.displacementCc,
    required this.isCargo,
    this.plateRegion,
    this.plateClass,
    this.plateKana,
    this.plateNumber,
    this.color,
    required this.fuelType,
    this.tankCapacityL,
    this.purchaseDate,
    this.purchaseOdometerKm,
    this.purchasePrice,
    required this.currentOdometerKm,
    this.photoPath,
    required this.isArchived,
    required this.isSevereCondition,
    required this.sortOrder,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($VehiclesTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || maker != null) {
      map['maker'] = Variable<String>(maker);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || grade != null) {
      map['grade'] = Variable<String>(grade);
    }
    if (!nullToAbsent || modelCode != null) {
      map['model_code'] = Variable<String>(modelCode);
    }
    if (!nullToAbsent || catalogMakerId != null) {
      map['catalog_maker_id'] = Variable<String>(catalogMakerId);
    }
    if (!nullToAbsent || generationCode != null) {
      map['generation_code'] = Variable<String>(generationCode);
    }
    if (!nullToAbsent || generationPhase != null) {
      map['generation_phase'] = Variable<String>(generationPhase);
    }
    if (!nullToAbsent || modelYear != null) {
      map['model_year'] = Variable<int>(modelYear);
    }
    if (!nullToAbsent || firstRegistrationDate != null) {
      map['first_registration_date'] = Variable<DateTime>(
        firstRegistrationDate,
      );
    }
    if (!nullToAbsent || displacementCc != null) {
      map['displacement_cc'] = Variable<int>(displacementCc);
    }
    map['is_cargo'] = Variable<bool>(isCargo);
    if (!nullToAbsent || plateRegion != null) {
      map['plate_region'] = Variable<String>(plateRegion);
    }
    if (!nullToAbsent || plateClass != null) {
      map['plate_class'] = Variable<String>(plateClass);
    }
    if (!nullToAbsent || plateKana != null) {
      map['plate_kana'] = Variable<String>(plateKana);
    }
    if (!nullToAbsent || plateNumber != null) {
      map['plate_number'] = Variable<String>(plateNumber);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    {
      map['fuel_type'] = Variable<String>(
        $VehiclesTable.$converterfuelType.toSql(fuelType),
      );
    }
    if (!nullToAbsent || tankCapacityL != null) {
      map['tank_capacity_l'] = Variable<double>(tankCapacityL);
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate);
    }
    if (!nullToAbsent || purchaseOdometerKm != null) {
      map['purchase_odometer_km'] = Variable<double>(purchaseOdometerKm);
    }
    if (!nullToAbsent || purchasePrice != null) {
      map['purchase_price'] = Variable<int>(purchasePrice);
    }
    map['current_odometer_km'] = Variable<double>(currentOdometerKm);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_severe_condition'] = Variable<bool>(isSevereCondition);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      kind: Value(kind),
      maker: maker == null && nullToAbsent
          ? const Value.absent()
          : Value(maker),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      grade: grade == null && nullToAbsent
          ? const Value.absent()
          : Value(grade),
      modelCode: modelCode == null && nullToAbsent
          ? const Value.absent()
          : Value(modelCode),
      catalogMakerId: catalogMakerId == null && nullToAbsent
          ? const Value.absent()
          : Value(catalogMakerId),
      generationCode: generationCode == null && nullToAbsent
          ? const Value.absent()
          : Value(generationCode),
      generationPhase: generationPhase == null && nullToAbsent
          ? const Value.absent()
          : Value(generationPhase),
      modelYear: modelYear == null && nullToAbsent
          ? const Value.absent()
          : Value(modelYear),
      firstRegistrationDate: firstRegistrationDate == null && nullToAbsent
          ? const Value.absent()
          : Value(firstRegistrationDate),
      displacementCc: displacementCc == null && nullToAbsent
          ? const Value.absent()
          : Value(displacementCc),
      isCargo: Value(isCargo),
      plateRegion: plateRegion == null && nullToAbsent
          ? const Value.absent()
          : Value(plateRegion),
      plateClass: plateClass == null && nullToAbsent
          ? const Value.absent()
          : Value(plateClass),
      plateKana: plateKana == null && nullToAbsent
          ? const Value.absent()
          : Value(plateKana),
      plateNumber: plateNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(plateNumber),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      fuelType: Value(fuelType),
      tankCapacityL: tankCapacityL == null && nullToAbsent
          ? const Value.absent()
          : Value(tankCapacityL),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      purchaseOdometerKm: purchaseOdometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseOdometerKm),
      purchasePrice: purchasePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePrice),
      currentOdometerKm: Value(currentOdometerKm),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      isArchived: Value(isArchived),
      isSevereCondition: Value(isSevereCondition),
      sortOrder: Value(sortOrder),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Vehicle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vehicle(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      kind: $VehiclesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      maker: serializer.fromJson<String?>(json['maker']),
      model: serializer.fromJson<String?>(json['model']),
      grade: serializer.fromJson<String?>(json['grade']),
      modelCode: serializer.fromJson<String?>(json['modelCode']),
      catalogMakerId: serializer.fromJson<String?>(json['catalogMakerId']),
      generationCode: serializer.fromJson<String?>(json['generationCode']),
      generationPhase: serializer.fromJson<String?>(json['generationPhase']),
      modelYear: serializer.fromJson<int?>(json['modelYear']),
      firstRegistrationDate: serializer.fromJson<DateTime?>(
        json['firstRegistrationDate'],
      ),
      displacementCc: serializer.fromJson<int?>(json['displacementCc']),
      isCargo: serializer.fromJson<bool>(json['isCargo']),
      plateRegion: serializer.fromJson<String?>(json['plateRegion']),
      plateClass: serializer.fromJson<String?>(json['plateClass']),
      plateKana: serializer.fromJson<String?>(json['plateKana']),
      plateNumber: serializer.fromJson<String?>(json['plateNumber']),
      color: serializer.fromJson<String?>(json['color']),
      fuelType: $VehiclesTable.$converterfuelType.fromJson(
        serializer.fromJson<String>(json['fuelType']),
      ),
      tankCapacityL: serializer.fromJson<double?>(json['tankCapacityL']),
      purchaseDate: serializer.fromJson<DateTime?>(json['purchaseDate']),
      purchaseOdometerKm: serializer.fromJson<double?>(
        json['purchaseOdometerKm'],
      ),
      purchasePrice: serializer.fromJson<int?>(json['purchasePrice']),
      currentOdometerKm: serializer.fromJson<double>(json['currentOdometerKm']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isSevereCondition: serializer.fromJson<bool>(json['isSevereCondition']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $VehiclesTable.$converterkind.toJson(kind),
      ),
      'maker': serializer.toJson<String?>(maker),
      'model': serializer.toJson<String?>(model),
      'grade': serializer.toJson<String?>(grade),
      'modelCode': serializer.toJson<String?>(modelCode),
      'catalogMakerId': serializer.toJson<String?>(catalogMakerId),
      'generationCode': serializer.toJson<String?>(generationCode),
      'generationPhase': serializer.toJson<String?>(generationPhase),
      'modelYear': serializer.toJson<int?>(modelYear),
      'firstRegistrationDate': serializer.toJson<DateTime?>(
        firstRegistrationDate,
      ),
      'displacementCc': serializer.toJson<int?>(displacementCc),
      'isCargo': serializer.toJson<bool>(isCargo),
      'plateRegion': serializer.toJson<String?>(plateRegion),
      'plateClass': serializer.toJson<String?>(plateClass),
      'plateKana': serializer.toJson<String?>(plateKana),
      'plateNumber': serializer.toJson<String?>(plateNumber),
      'color': serializer.toJson<String?>(color),
      'fuelType': serializer.toJson<String>(
        $VehiclesTable.$converterfuelType.toJson(fuelType),
      ),
      'tankCapacityL': serializer.toJson<double?>(tankCapacityL),
      'purchaseDate': serializer.toJson<DateTime?>(purchaseDate),
      'purchaseOdometerKm': serializer.toJson<double?>(purchaseOdometerKm),
      'purchasePrice': serializer.toJson<int?>(purchasePrice),
      'currentOdometerKm': serializer.toJson<double>(currentOdometerKm),
      'photoPath': serializer.toJson<String?>(photoPath),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isSevereCondition': serializer.toJson<bool>(isSevereCondition),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'note': serializer.toJson<String?>(note),
    };
  }

  Vehicle copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    VehicleKind? kind,
    Value<String?> maker = const Value.absent(),
    Value<String?> model = const Value.absent(),
    Value<String?> grade = const Value.absent(),
    Value<String?> modelCode = const Value.absent(),
    Value<String?> catalogMakerId = const Value.absent(),
    Value<String?> generationCode = const Value.absent(),
    Value<String?> generationPhase = const Value.absent(),
    Value<int?> modelYear = const Value.absent(),
    Value<DateTime?> firstRegistrationDate = const Value.absent(),
    Value<int?> displacementCc = const Value.absent(),
    bool? isCargo,
    Value<String?> plateRegion = const Value.absent(),
    Value<String?> plateClass = const Value.absent(),
    Value<String?> plateKana = const Value.absent(),
    Value<String?> plateNumber = const Value.absent(),
    Value<String?> color = const Value.absent(),
    FuelType? fuelType,
    Value<double?> tankCapacityL = const Value.absent(),
    Value<DateTime?> purchaseDate = const Value.absent(),
    Value<double?> purchaseOdometerKm = const Value.absent(),
    Value<int?> purchasePrice = const Value.absent(),
    double? currentOdometerKm,
    Value<String?> photoPath = const Value.absent(),
    bool? isArchived,
    bool? isSevereCondition,
    int? sortOrder,
    Value<String?> note = const Value.absent(),
  }) => Vehicle(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    maker: maker.present ? maker.value : this.maker,
    model: model.present ? model.value : this.model,
    grade: grade.present ? grade.value : this.grade,
    modelCode: modelCode.present ? modelCode.value : this.modelCode,
    catalogMakerId: catalogMakerId.present
        ? catalogMakerId.value
        : this.catalogMakerId,
    generationCode: generationCode.present
        ? generationCode.value
        : this.generationCode,
    generationPhase: generationPhase.present
        ? generationPhase.value
        : this.generationPhase,
    modelYear: modelYear.present ? modelYear.value : this.modelYear,
    firstRegistrationDate: firstRegistrationDate.present
        ? firstRegistrationDate.value
        : this.firstRegistrationDate,
    displacementCc: displacementCc.present
        ? displacementCc.value
        : this.displacementCc,
    isCargo: isCargo ?? this.isCargo,
    plateRegion: plateRegion.present ? plateRegion.value : this.plateRegion,
    plateClass: plateClass.present ? plateClass.value : this.plateClass,
    plateKana: plateKana.present ? plateKana.value : this.plateKana,
    plateNumber: plateNumber.present ? plateNumber.value : this.plateNumber,
    color: color.present ? color.value : this.color,
    fuelType: fuelType ?? this.fuelType,
    tankCapacityL: tankCapacityL.present
        ? tankCapacityL.value
        : this.tankCapacityL,
    purchaseDate: purchaseDate.present ? purchaseDate.value : this.purchaseDate,
    purchaseOdometerKm: purchaseOdometerKm.present
        ? purchaseOdometerKm.value
        : this.purchaseOdometerKm,
    purchasePrice: purchasePrice.present
        ? purchasePrice.value
        : this.purchasePrice,
    currentOdometerKm: currentOdometerKm ?? this.currentOdometerKm,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    isArchived: isArchived ?? this.isArchived,
    isSevereCondition: isSevereCondition ?? this.isSevereCondition,
    sortOrder: sortOrder ?? this.sortOrder,
    note: note.present ? note.value : this.note,
  );
  Vehicle copyWithCompanion(VehiclesCompanion data) {
    return Vehicle(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      maker: data.maker.present ? data.maker.value : this.maker,
      model: data.model.present ? data.model.value : this.model,
      grade: data.grade.present ? data.grade.value : this.grade,
      modelCode: data.modelCode.present ? data.modelCode.value : this.modelCode,
      catalogMakerId: data.catalogMakerId.present
          ? data.catalogMakerId.value
          : this.catalogMakerId,
      generationCode: data.generationCode.present
          ? data.generationCode.value
          : this.generationCode,
      generationPhase: data.generationPhase.present
          ? data.generationPhase.value
          : this.generationPhase,
      modelYear: data.modelYear.present ? data.modelYear.value : this.modelYear,
      firstRegistrationDate: data.firstRegistrationDate.present
          ? data.firstRegistrationDate.value
          : this.firstRegistrationDate,
      displacementCc: data.displacementCc.present
          ? data.displacementCc.value
          : this.displacementCc,
      isCargo: data.isCargo.present ? data.isCargo.value : this.isCargo,
      plateRegion: data.plateRegion.present
          ? data.plateRegion.value
          : this.plateRegion,
      plateClass: data.plateClass.present
          ? data.plateClass.value
          : this.plateClass,
      plateKana: data.plateKana.present ? data.plateKana.value : this.plateKana,
      plateNumber: data.plateNumber.present
          ? data.plateNumber.value
          : this.plateNumber,
      color: data.color.present ? data.color.value : this.color,
      fuelType: data.fuelType.present ? data.fuelType.value : this.fuelType,
      tankCapacityL: data.tankCapacityL.present
          ? data.tankCapacityL.value
          : this.tankCapacityL,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      purchaseOdometerKm: data.purchaseOdometerKm.present
          ? data.purchaseOdometerKm.value
          : this.purchaseOdometerKm,
      purchasePrice: data.purchasePrice.present
          ? data.purchasePrice.value
          : this.purchasePrice,
      currentOdometerKm: data.currentOdometerKm.present
          ? data.currentOdometerKm.value
          : this.currentOdometerKm,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isSevereCondition: data.isSevereCondition.present
          ? data.isSevereCondition.value
          : this.isSevereCondition,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vehicle(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('maker: $maker, ')
          ..write('model: $model, ')
          ..write('grade: $grade, ')
          ..write('modelCode: $modelCode, ')
          ..write('catalogMakerId: $catalogMakerId, ')
          ..write('generationCode: $generationCode, ')
          ..write('generationPhase: $generationPhase, ')
          ..write('modelYear: $modelYear, ')
          ..write('firstRegistrationDate: $firstRegistrationDate, ')
          ..write('displacementCc: $displacementCc, ')
          ..write('isCargo: $isCargo, ')
          ..write('plateRegion: $plateRegion, ')
          ..write('plateClass: $plateClass, ')
          ..write('plateKana: $plateKana, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('color: $color, ')
          ..write('fuelType: $fuelType, ')
          ..write('tankCapacityL: $tankCapacityL, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchaseOdometerKm: $purchaseOdometerKm, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('currentOdometerKm: $currentOdometerKm, ')
          ..write('photoPath: $photoPath, ')
          ..write('isArchived: $isArchived, ')
          ..write('isSevereCondition: $isSevereCondition, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    kind,
    maker,
    model,
    grade,
    modelCode,
    catalogMakerId,
    generationCode,
    generationPhase,
    modelYear,
    firstRegistrationDate,
    displacementCc,
    isCargo,
    plateRegion,
    plateClass,
    plateKana,
    plateNumber,
    color,
    fuelType,
    tankCapacityL,
    purchaseDate,
    purchaseOdometerKm,
    purchasePrice,
    currentOdometerKm,
    photoPath,
    isArchived,
    isSevereCondition,
    sortOrder,
    note,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vehicle &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.maker == this.maker &&
          other.model == this.model &&
          other.grade == this.grade &&
          other.modelCode == this.modelCode &&
          other.catalogMakerId == this.catalogMakerId &&
          other.generationCode == this.generationCode &&
          other.generationPhase == this.generationPhase &&
          other.modelYear == this.modelYear &&
          other.firstRegistrationDate == this.firstRegistrationDate &&
          other.displacementCc == this.displacementCc &&
          other.isCargo == this.isCargo &&
          other.plateRegion == this.plateRegion &&
          other.plateClass == this.plateClass &&
          other.plateKana == this.plateKana &&
          other.plateNumber == this.plateNumber &&
          other.color == this.color &&
          other.fuelType == this.fuelType &&
          other.tankCapacityL == this.tankCapacityL &&
          other.purchaseDate == this.purchaseDate &&
          other.purchaseOdometerKm == this.purchaseOdometerKm &&
          other.purchasePrice == this.purchasePrice &&
          other.currentOdometerKm == this.currentOdometerKm &&
          other.photoPath == this.photoPath &&
          other.isArchived == this.isArchived &&
          other.isSevereCondition == this.isSevereCondition &&
          other.sortOrder == this.sortOrder &&
          other.note == this.note);
}

class VehiclesCompanion extends UpdateCompanion<Vehicle> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<VehicleKind> kind;
  final Value<String?> maker;
  final Value<String?> model;
  final Value<String?> grade;
  final Value<String?> modelCode;
  final Value<String?> catalogMakerId;
  final Value<String?> generationCode;
  final Value<String?> generationPhase;
  final Value<int?> modelYear;
  final Value<DateTime?> firstRegistrationDate;
  final Value<int?> displacementCc;
  final Value<bool> isCargo;
  final Value<String?> plateRegion;
  final Value<String?> plateClass;
  final Value<String?> plateKana;
  final Value<String?> plateNumber;
  final Value<String?> color;
  final Value<FuelType> fuelType;
  final Value<double?> tankCapacityL;
  final Value<DateTime?> purchaseDate;
  final Value<double?> purchaseOdometerKm;
  final Value<int?> purchasePrice;
  final Value<double> currentOdometerKm;
  final Value<String?> photoPath;
  final Value<bool> isArchived;
  final Value<bool> isSevereCondition;
  final Value<int> sortOrder;
  final Value<String?> note;
  final Value<int> rowid;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.maker = const Value.absent(),
    this.model = const Value.absent(),
    this.grade = const Value.absent(),
    this.modelCode = const Value.absent(),
    this.catalogMakerId = const Value.absent(),
    this.generationCode = const Value.absent(),
    this.generationPhase = const Value.absent(),
    this.modelYear = const Value.absent(),
    this.firstRegistrationDate = const Value.absent(),
    this.displacementCc = const Value.absent(),
    this.isCargo = const Value.absent(),
    this.plateRegion = const Value.absent(),
    this.plateClass = const Value.absent(),
    this.plateKana = const Value.absent(),
    this.plateNumber = const Value.absent(),
    this.color = const Value.absent(),
    this.fuelType = const Value.absent(),
    this.tankCapacityL = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchaseOdometerKm = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.currentOdometerKm = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isSevereCondition = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required VehicleKind kind,
    this.maker = const Value.absent(),
    this.model = const Value.absent(),
    this.grade = const Value.absent(),
    this.modelCode = const Value.absent(),
    this.catalogMakerId = const Value.absent(),
    this.generationCode = const Value.absent(),
    this.generationPhase = const Value.absent(),
    this.modelYear = const Value.absent(),
    this.firstRegistrationDate = const Value.absent(),
    this.displacementCc = const Value.absent(),
    this.isCargo = const Value.absent(),
    this.plateRegion = const Value.absent(),
    this.plateClass = const Value.absent(),
    this.plateKana = const Value.absent(),
    this.plateNumber = const Value.absent(),
    this.color = const Value.absent(),
    this.fuelType = const Value.absent(),
    this.tankCapacityL = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchaseOdometerKm = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.currentOdometerKm = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isSevereCondition = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind);
  static Insertable<Vehicle> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? maker,
    Expression<String>? model,
    Expression<String>? grade,
    Expression<String>? modelCode,
    Expression<String>? catalogMakerId,
    Expression<String>? generationCode,
    Expression<String>? generationPhase,
    Expression<int>? modelYear,
    Expression<DateTime>? firstRegistrationDate,
    Expression<int>? displacementCc,
    Expression<bool>? isCargo,
    Expression<String>? plateRegion,
    Expression<String>? plateClass,
    Expression<String>? plateKana,
    Expression<String>? plateNumber,
    Expression<String>? color,
    Expression<String>? fuelType,
    Expression<double>? tankCapacityL,
    Expression<DateTime>? purchaseDate,
    Expression<double>? purchaseOdometerKm,
    Expression<int>? purchasePrice,
    Expression<double>? currentOdometerKm,
    Expression<String>? photoPath,
    Expression<bool>? isArchived,
    Expression<bool>? isSevereCondition,
    Expression<int>? sortOrder,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (maker != null) 'maker': maker,
      if (model != null) 'model': model,
      if (grade != null) 'grade': grade,
      if (modelCode != null) 'model_code': modelCode,
      if (catalogMakerId != null) 'catalog_maker_id': catalogMakerId,
      if (generationCode != null) 'generation_code': generationCode,
      if (generationPhase != null) 'generation_phase': generationPhase,
      if (modelYear != null) 'model_year': modelYear,
      if (firstRegistrationDate != null)
        'first_registration_date': firstRegistrationDate,
      if (displacementCc != null) 'displacement_cc': displacementCc,
      if (isCargo != null) 'is_cargo': isCargo,
      if (plateRegion != null) 'plate_region': plateRegion,
      if (plateClass != null) 'plate_class': plateClass,
      if (plateKana != null) 'plate_kana': plateKana,
      if (plateNumber != null) 'plate_number': plateNumber,
      if (color != null) 'color': color,
      if (fuelType != null) 'fuel_type': fuelType,
      if (tankCapacityL != null) 'tank_capacity_l': tankCapacityL,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (purchaseOdometerKm != null)
        'purchase_odometer_km': purchaseOdometerKm,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (currentOdometerKm != null) 'current_odometer_km': currentOdometerKm,
      if (photoPath != null) 'photo_path': photoPath,
      if (isArchived != null) 'is_archived': isArchived,
      if (isSevereCondition != null) 'is_severe_condition': isSevereCondition,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<VehicleKind>? kind,
    Value<String?>? maker,
    Value<String?>? model,
    Value<String?>? grade,
    Value<String?>? modelCode,
    Value<String?>? catalogMakerId,
    Value<String?>? generationCode,
    Value<String?>? generationPhase,
    Value<int?>? modelYear,
    Value<DateTime?>? firstRegistrationDate,
    Value<int?>? displacementCc,
    Value<bool>? isCargo,
    Value<String?>? plateRegion,
    Value<String?>? plateClass,
    Value<String?>? plateKana,
    Value<String?>? plateNumber,
    Value<String?>? color,
    Value<FuelType>? fuelType,
    Value<double?>? tankCapacityL,
    Value<DateTime?>? purchaseDate,
    Value<double?>? purchaseOdometerKm,
    Value<int?>? purchasePrice,
    Value<double>? currentOdometerKm,
    Value<String?>? photoPath,
    Value<bool>? isArchived,
    Value<bool>? isSevereCondition,
    Value<int>? sortOrder,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      maker: maker ?? this.maker,
      model: model ?? this.model,
      grade: grade ?? this.grade,
      modelCode: modelCode ?? this.modelCode,
      catalogMakerId: catalogMakerId ?? this.catalogMakerId,
      generationCode: generationCode ?? this.generationCode,
      generationPhase: generationPhase ?? this.generationPhase,
      modelYear: modelYear ?? this.modelYear,
      firstRegistrationDate:
          firstRegistrationDate ?? this.firstRegistrationDate,
      displacementCc: displacementCc ?? this.displacementCc,
      isCargo: isCargo ?? this.isCargo,
      plateRegion: plateRegion ?? this.plateRegion,
      plateClass: plateClass ?? this.plateClass,
      plateKana: plateKana ?? this.plateKana,
      plateNumber: plateNumber ?? this.plateNumber,
      color: color ?? this.color,
      fuelType: fuelType ?? this.fuelType,
      tankCapacityL: tankCapacityL ?? this.tankCapacityL,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchaseOdometerKm: purchaseOdometerKm ?? this.purchaseOdometerKm,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      currentOdometerKm: currentOdometerKm ?? this.currentOdometerKm,
      photoPath: photoPath ?? this.photoPath,
      isArchived: isArchived ?? this.isArchived,
      isSevereCondition: isSevereCondition ?? this.isSevereCondition,
      sortOrder: sortOrder ?? this.sortOrder,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $VehiclesTable.$converterkind.toSql(kind.value),
      );
    }
    if (maker.present) {
      map['maker'] = Variable<String>(maker.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (modelCode.present) {
      map['model_code'] = Variable<String>(modelCode.value);
    }
    if (catalogMakerId.present) {
      map['catalog_maker_id'] = Variable<String>(catalogMakerId.value);
    }
    if (generationCode.present) {
      map['generation_code'] = Variable<String>(generationCode.value);
    }
    if (generationPhase.present) {
      map['generation_phase'] = Variable<String>(generationPhase.value);
    }
    if (modelYear.present) {
      map['model_year'] = Variable<int>(modelYear.value);
    }
    if (firstRegistrationDate.present) {
      map['first_registration_date'] = Variable<DateTime>(
        firstRegistrationDate.value,
      );
    }
    if (displacementCc.present) {
      map['displacement_cc'] = Variable<int>(displacementCc.value);
    }
    if (isCargo.present) {
      map['is_cargo'] = Variable<bool>(isCargo.value);
    }
    if (plateRegion.present) {
      map['plate_region'] = Variable<String>(plateRegion.value);
    }
    if (plateClass.present) {
      map['plate_class'] = Variable<String>(plateClass.value);
    }
    if (plateKana.present) {
      map['plate_kana'] = Variable<String>(plateKana.value);
    }
    if (plateNumber.present) {
      map['plate_number'] = Variable<String>(plateNumber.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (fuelType.present) {
      map['fuel_type'] = Variable<String>(
        $VehiclesTable.$converterfuelType.toSql(fuelType.value),
      );
    }
    if (tankCapacityL.present) {
      map['tank_capacity_l'] = Variable<double>(tankCapacityL.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (purchaseOdometerKm.present) {
      map['purchase_odometer_km'] = Variable<double>(purchaseOdometerKm.value);
    }
    if (purchasePrice.present) {
      map['purchase_price'] = Variable<int>(purchasePrice.value);
    }
    if (currentOdometerKm.present) {
      map['current_odometer_km'] = Variable<double>(currentOdometerKm.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isSevereCondition.present) {
      map['is_severe_condition'] = Variable<bool>(isSevereCondition.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('maker: $maker, ')
          ..write('model: $model, ')
          ..write('grade: $grade, ')
          ..write('modelCode: $modelCode, ')
          ..write('catalogMakerId: $catalogMakerId, ')
          ..write('generationCode: $generationCode, ')
          ..write('generationPhase: $generationPhase, ')
          ..write('modelYear: $modelYear, ')
          ..write('firstRegistrationDate: $firstRegistrationDate, ')
          ..write('displacementCc: $displacementCc, ')
          ..write('isCargo: $isCargo, ')
          ..write('plateRegion: $plateRegion, ')
          ..write('plateClass: $plateClass, ')
          ..write('plateKana: $plateKana, ')
          ..write('plateNumber: $plateNumber, ')
          ..write('color: $color, ')
          ..write('fuelType: $fuelType, ')
          ..write('tankCapacityL: $tankCapacityL, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchaseOdometerKm: $purchaseOdometerKm, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('currentOdometerKm: $currentOdometerKm, ')
          ..write('photoPath: $photoPath, ')
          ..write('isArchived: $isArchived, ')
          ..write('isSevereCondition: $isSevereCondition, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehiclePartSpecsTable extends VehiclePartSpecs
    with TableInfo<$VehiclePartSpecsTable, VehiclePartSpec> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclePartSpecsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _wiperDriverMmMeta = const VerificationMeta(
    'wiperDriverMm',
  );
  @override
  late final GeneratedColumn<int> wiperDriverMm = GeneratedColumn<int>(
    'wiper_driver_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wiperPassengerMmMeta = const VerificationMeta(
    'wiperPassengerMm',
  );
  @override
  late final GeneratedColumn<int> wiperPassengerMm = GeneratedColumn<int>(
    'wiper_passenger_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wiperRearMmMeta = const VerificationMeta(
    'wiperRearMm',
  );
  @override
  late final GeneratedColumn<int> wiperRearMm = GeneratedColumn<int>(
    'wiper_rear_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wiperAttachmentMeta = const VerificationMeta(
    'wiperAttachment',
  );
  @override
  late final GeneratedColumn<String> wiperAttachment = GeneratedColumn<String>(
    'wiper_attachment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batteryModelMeta = const VerificationMeta(
    'batteryModel',
  );
  @override
  late final GeneratedColumn<String> batteryModel = GeneratedColumn<String>(
    'battery_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oilViscosityMeta = const VerificationMeta(
    'oilViscosity',
  );
  @override
  late final GeneratedColumn<String> oilViscosity = GeneratedColumn<String>(
    'oil_viscosity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oilSpecMeta = const VerificationMeta(
    'oilSpec',
  );
  @override
  late final GeneratedColumn<String> oilSpec = GeneratedColumn<String>(
    'oil_spec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oilCapacityLMeta = const VerificationMeta(
    'oilCapacityL',
  );
  @override
  late final GeneratedColumn<double> oilCapacityL = GeneratedColumn<double>(
    'oil_capacity_l',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tireSizeMeta = const VerificationMeta(
    'tireSize',
  );
  @override
  late final GeneratedColumn<String> tireSize = GeneratedColumn<String>(
    'tire_size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _engineAirFilterNoMeta = const VerificationMeta(
    'engineAirFilterNo',
  );
  @override
  late final GeneratedColumn<String> engineAirFilterNo =
      GeneratedColumn<String>(
        'engine_air_filter_no',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _cabinAirFilterNoMeta = const VerificationMeta(
    'cabinAirFilterNo',
  );
  @override
  late final GeneratedColumn<String> cabinAirFilterNo = GeneratedColumn<String>(
    'cabin_air_filter_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sparkPlugModelMeta = const VerificationMeta(
    'sparkPlugModel',
  );
  @override
  late final GeneratedColumn<String> sparkPlugModel = GeneratedColumn<String>(
    'spark_plug_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    wiperDriverMm,
    wiperPassengerMm,
    wiperRearMm,
    wiperAttachment,
    batteryModel,
    oilViscosity,
    oilSpec,
    oilCapacityL,
    tireSize,
    engineAirFilterNo,
    cabinAirFilterNo,
    sparkPlugModel,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_part_specs';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehiclePartSpec> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('wiper_driver_mm')) {
      context.handle(
        _wiperDriverMmMeta,
        wiperDriverMm.isAcceptableOrUnknown(
          data['wiper_driver_mm']!,
          _wiperDriverMmMeta,
        ),
      );
    }
    if (data.containsKey('wiper_passenger_mm')) {
      context.handle(
        _wiperPassengerMmMeta,
        wiperPassengerMm.isAcceptableOrUnknown(
          data['wiper_passenger_mm']!,
          _wiperPassengerMmMeta,
        ),
      );
    }
    if (data.containsKey('wiper_rear_mm')) {
      context.handle(
        _wiperRearMmMeta,
        wiperRearMm.isAcceptableOrUnknown(
          data['wiper_rear_mm']!,
          _wiperRearMmMeta,
        ),
      );
    }
    if (data.containsKey('wiper_attachment')) {
      context.handle(
        _wiperAttachmentMeta,
        wiperAttachment.isAcceptableOrUnknown(
          data['wiper_attachment']!,
          _wiperAttachmentMeta,
        ),
      );
    }
    if (data.containsKey('battery_model')) {
      context.handle(
        _batteryModelMeta,
        batteryModel.isAcceptableOrUnknown(
          data['battery_model']!,
          _batteryModelMeta,
        ),
      );
    }
    if (data.containsKey('oil_viscosity')) {
      context.handle(
        _oilViscosityMeta,
        oilViscosity.isAcceptableOrUnknown(
          data['oil_viscosity']!,
          _oilViscosityMeta,
        ),
      );
    }
    if (data.containsKey('oil_spec')) {
      context.handle(
        _oilSpecMeta,
        oilSpec.isAcceptableOrUnknown(data['oil_spec']!, _oilSpecMeta),
      );
    }
    if (data.containsKey('oil_capacity_l')) {
      context.handle(
        _oilCapacityLMeta,
        oilCapacityL.isAcceptableOrUnknown(
          data['oil_capacity_l']!,
          _oilCapacityLMeta,
        ),
      );
    }
    if (data.containsKey('tire_size')) {
      context.handle(
        _tireSizeMeta,
        tireSize.isAcceptableOrUnknown(data['tire_size']!, _tireSizeMeta),
      );
    }
    if (data.containsKey('engine_air_filter_no')) {
      context.handle(
        _engineAirFilterNoMeta,
        engineAirFilterNo.isAcceptableOrUnknown(
          data['engine_air_filter_no']!,
          _engineAirFilterNoMeta,
        ),
      );
    }
    if (data.containsKey('cabin_air_filter_no')) {
      context.handle(
        _cabinAirFilterNoMeta,
        cabinAirFilterNo.isAcceptableOrUnknown(
          data['cabin_air_filter_no']!,
          _cabinAirFilterNoMeta,
        ),
      );
    }
    if (data.containsKey('spark_plug_model')) {
      context.handle(
        _sparkPlugModelMeta,
        sparkPlugModel.isAcceptableOrUnknown(
          data['spark_plug_model']!,
          _sparkPlugModelMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {vehicleId},
  ];
  @override
  VehiclePartSpec map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehiclePartSpec(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      wiperDriverMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wiper_driver_mm'],
      ),
      wiperPassengerMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wiper_passenger_mm'],
      ),
      wiperRearMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wiper_rear_mm'],
      ),
      wiperAttachment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wiper_attachment'],
      ),
      batteryModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}battery_model'],
      ),
      oilViscosity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oil_viscosity'],
      ),
      oilSpec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oil_spec'],
      ),
      oilCapacityL: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}oil_capacity_l'],
      ),
      tireSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tire_size'],
      ),
      engineAirFilterNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_air_filter_no'],
      ),
      cabinAirFilterNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cabin_air_filter_no'],
      ),
      sparkPlugModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spark_plug_model'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $VehiclePartSpecsTable createAlias(String alias) {
    return $VehiclePartSpecsTable(attachedDatabase, alias);
  }
}

class VehiclePartSpec extends DataClass implements Insertable<VehiclePartSpec> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final int? wiperDriverMm;
  final int? wiperPassengerMm;
  final int? wiperRearMm;

  /// 取付形状（Uフックなど）。
  final String? wiperAttachment;

  /// 例: `60B24L`
  final String? batteryModel;

  /// 例: `0W-20`
  final String? oilViscosity;

  /// 例: `SP GF-6A`
  final String? oilSpec;
  final double? oilCapacityL;

  /// 例: `195/65R15 91H`
  final String? tireSize;
  final String? engineAirFilterNo;
  final String? cabinAirFilterNo;
  final String? sparkPlugModel;
  final String? note;
  const VehiclePartSpec({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    this.wiperDriverMm,
    this.wiperPassengerMm,
    this.wiperRearMm,
    this.wiperAttachment,
    this.batteryModel,
    this.oilViscosity,
    this.oilSpec,
    this.oilCapacityL,
    this.tireSize,
    this.engineAirFilterNo,
    this.cabinAirFilterNo,
    this.sparkPlugModel,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    if (!nullToAbsent || wiperDriverMm != null) {
      map['wiper_driver_mm'] = Variable<int>(wiperDriverMm);
    }
    if (!nullToAbsent || wiperPassengerMm != null) {
      map['wiper_passenger_mm'] = Variable<int>(wiperPassengerMm);
    }
    if (!nullToAbsent || wiperRearMm != null) {
      map['wiper_rear_mm'] = Variable<int>(wiperRearMm);
    }
    if (!nullToAbsent || wiperAttachment != null) {
      map['wiper_attachment'] = Variable<String>(wiperAttachment);
    }
    if (!nullToAbsent || batteryModel != null) {
      map['battery_model'] = Variable<String>(batteryModel);
    }
    if (!nullToAbsent || oilViscosity != null) {
      map['oil_viscosity'] = Variable<String>(oilViscosity);
    }
    if (!nullToAbsent || oilSpec != null) {
      map['oil_spec'] = Variable<String>(oilSpec);
    }
    if (!nullToAbsent || oilCapacityL != null) {
      map['oil_capacity_l'] = Variable<double>(oilCapacityL);
    }
    if (!nullToAbsent || tireSize != null) {
      map['tire_size'] = Variable<String>(tireSize);
    }
    if (!nullToAbsent || engineAirFilterNo != null) {
      map['engine_air_filter_no'] = Variable<String>(engineAirFilterNo);
    }
    if (!nullToAbsent || cabinAirFilterNo != null) {
      map['cabin_air_filter_no'] = Variable<String>(cabinAirFilterNo);
    }
    if (!nullToAbsent || sparkPlugModel != null) {
      map['spark_plug_model'] = Variable<String>(sparkPlugModel);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  VehiclePartSpecsCompanion toCompanion(bool nullToAbsent) {
    return VehiclePartSpecsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      wiperDriverMm: wiperDriverMm == null && nullToAbsent
          ? const Value.absent()
          : Value(wiperDriverMm),
      wiperPassengerMm: wiperPassengerMm == null && nullToAbsent
          ? const Value.absent()
          : Value(wiperPassengerMm),
      wiperRearMm: wiperRearMm == null && nullToAbsent
          ? const Value.absent()
          : Value(wiperRearMm),
      wiperAttachment: wiperAttachment == null && nullToAbsent
          ? const Value.absent()
          : Value(wiperAttachment),
      batteryModel: batteryModel == null && nullToAbsent
          ? const Value.absent()
          : Value(batteryModel),
      oilViscosity: oilViscosity == null && nullToAbsent
          ? const Value.absent()
          : Value(oilViscosity),
      oilSpec: oilSpec == null && nullToAbsent
          ? const Value.absent()
          : Value(oilSpec),
      oilCapacityL: oilCapacityL == null && nullToAbsent
          ? const Value.absent()
          : Value(oilCapacityL),
      tireSize: tireSize == null && nullToAbsent
          ? const Value.absent()
          : Value(tireSize),
      engineAirFilterNo: engineAirFilterNo == null && nullToAbsent
          ? const Value.absent()
          : Value(engineAirFilterNo),
      cabinAirFilterNo: cabinAirFilterNo == null && nullToAbsent
          ? const Value.absent()
          : Value(cabinAirFilterNo),
      sparkPlugModel: sparkPlugModel == null && nullToAbsent
          ? const Value.absent()
          : Value(sparkPlugModel),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory VehiclePartSpec.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehiclePartSpec(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      wiperDriverMm: serializer.fromJson<int?>(json['wiperDriverMm']),
      wiperPassengerMm: serializer.fromJson<int?>(json['wiperPassengerMm']),
      wiperRearMm: serializer.fromJson<int?>(json['wiperRearMm']),
      wiperAttachment: serializer.fromJson<String?>(json['wiperAttachment']),
      batteryModel: serializer.fromJson<String?>(json['batteryModel']),
      oilViscosity: serializer.fromJson<String?>(json['oilViscosity']),
      oilSpec: serializer.fromJson<String?>(json['oilSpec']),
      oilCapacityL: serializer.fromJson<double?>(json['oilCapacityL']),
      tireSize: serializer.fromJson<String?>(json['tireSize']),
      engineAirFilterNo: serializer.fromJson<String?>(
        json['engineAirFilterNo'],
      ),
      cabinAirFilterNo: serializer.fromJson<String?>(json['cabinAirFilterNo']),
      sparkPlugModel: serializer.fromJson<String?>(json['sparkPlugModel']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'wiperDriverMm': serializer.toJson<int?>(wiperDriverMm),
      'wiperPassengerMm': serializer.toJson<int?>(wiperPassengerMm),
      'wiperRearMm': serializer.toJson<int?>(wiperRearMm),
      'wiperAttachment': serializer.toJson<String?>(wiperAttachment),
      'batteryModel': serializer.toJson<String?>(batteryModel),
      'oilViscosity': serializer.toJson<String?>(oilViscosity),
      'oilSpec': serializer.toJson<String?>(oilSpec),
      'oilCapacityL': serializer.toJson<double?>(oilCapacityL),
      'tireSize': serializer.toJson<String?>(tireSize),
      'engineAirFilterNo': serializer.toJson<String?>(engineAirFilterNo),
      'cabinAirFilterNo': serializer.toJson<String?>(cabinAirFilterNo),
      'sparkPlugModel': serializer.toJson<String?>(sparkPlugModel),
      'note': serializer.toJson<String?>(note),
    };
  }

  VehiclePartSpec copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    Value<int?> wiperDriverMm = const Value.absent(),
    Value<int?> wiperPassengerMm = const Value.absent(),
    Value<int?> wiperRearMm = const Value.absent(),
    Value<String?> wiperAttachment = const Value.absent(),
    Value<String?> batteryModel = const Value.absent(),
    Value<String?> oilViscosity = const Value.absent(),
    Value<String?> oilSpec = const Value.absent(),
    Value<double?> oilCapacityL = const Value.absent(),
    Value<String?> tireSize = const Value.absent(),
    Value<String?> engineAirFilterNo = const Value.absent(),
    Value<String?> cabinAirFilterNo = const Value.absent(),
    Value<String?> sparkPlugModel = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => VehiclePartSpec(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    wiperDriverMm: wiperDriverMm.present
        ? wiperDriverMm.value
        : this.wiperDriverMm,
    wiperPassengerMm: wiperPassengerMm.present
        ? wiperPassengerMm.value
        : this.wiperPassengerMm,
    wiperRearMm: wiperRearMm.present ? wiperRearMm.value : this.wiperRearMm,
    wiperAttachment: wiperAttachment.present
        ? wiperAttachment.value
        : this.wiperAttachment,
    batteryModel: batteryModel.present ? batteryModel.value : this.batteryModel,
    oilViscosity: oilViscosity.present ? oilViscosity.value : this.oilViscosity,
    oilSpec: oilSpec.present ? oilSpec.value : this.oilSpec,
    oilCapacityL: oilCapacityL.present ? oilCapacityL.value : this.oilCapacityL,
    tireSize: tireSize.present ? tireSize.value : this.tireSize,
    engineAirFilterNo: engineAirFilterNo.present
        ? engineAirFilterNo.value
        : this.engineAirFilterNo,
    cabinAirFilterNo: cabinAirFilterNo.present
        ? cabinAirFilterNo.value
        : this.cabinAirFilterNo,
    sparkPlugModel: sparkPlugModel.present
        ? sparkPlugModel.value
        : this.sparkPlugModel,
    note: note.present ? note.value : this.note,
  );
  VehiclePartSpec copyWithCompanion(VehiclePartSpecsCompanion data) {
    return VehiclePartSpec(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      wiperDriverMm: data.wiperDriverMm.present
          ? data.wiperDriverMm.value
          : this.wiperDriverMm,
      wiperPassengerMm: data.wiperPassengerMm.present
          ? data.wiperPassengerMm.value
          : this.wiperPassengerMm,
      wiperRearMm: data.wiperRearMm.present
          ? data.wiperRearMm.value
          : this.wiperRearMm,
      wiperAttachment: data.wiperAttachment.present
          ? data.wiperAttachment.value
          : this.wiperAttachment,
      batteryModel: data.batteryModel.present
          ? data.batteryModel.value
          : this.batteryModel,
      oilViscosity: data.oilViscosity.present
          ? data.oilViscosity.value
          : this.oilViscosity,
      oilSpec: data.oilSpec.present ? data.oilSpec.value : this.oilSpec,
      oilCapacityL: data.oilCapacityL.present
          ? data.oilCapacityL.value
          : this.oilCapacityL,
      tireSize: data.tireSize.present ? data.tireSize.value : this.tireSize,
      engineAirFilterNo: data.engineAirFilterNo.present
          ? data.engineAirFilterNo.value
          : this.engineAirFilterNo,
      cabinAirFilterNo: data.cabinAirFilterNo.present
          ? data.cabinAirFilterNo.value
          : this.cabinAirFilterNo,
      sparkPlugModel: data.sparkPlugModel.present
          ? data.sparkPlugModel.value
          : this.sparkPlugModel,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehiclePartSpec(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('wiperDriverMm: $wiperDriverMm, ')
          ..write('wiperPassengerMm: $wiperPassengerMm, ')
          ..write('wiperRearMm: $wiperRearMm, ')
          ..write('wiperAttachment: $wiperAttachment, ')
          ..write('batteryModel: $batteryModel, ')
          ..write('oilViscosity: $oilViscosity, ')
          ..write('oilSpec: $oilSpec, ')
          ..write('oilCapacityL: $oilCapacityL, ')
          ..write('tireSize: $tireSize, ')
          ..write('engineAirFilterNo: $engineAirFilterNo, ')
          ..write('cabinAirFilterNo: $cabinAirFilterNo, ')
          ..write('sparkPlugModel: $sparkPlugModel, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    wiperDriverMm,
    wiperPassengerMm,
    wiperRearMm,
    wiperAttachment,
    batteryModel,
    oilViscosity,
    oilSpec,
    oilCapacityL,
    tireSize,
    engineAirFilterNo,
    cabinAirFilterNo,
    sparkPlugModel,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehiclePartSpec &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.wiperDriverMm == this.wiperDriverMm &&
          other.wiperPassengerMm == this.wiperPassengerMm &&
          other.wiperRearMm == this.wiperRearMm &&
          other.wiperAttachment == this.wiperAttachment &&
          other.batteryModel == this.batteryModel &&
          other.oilViscosity == this.oilViscosity &&
          other.oilSpec == this.oilSpec &&
          other.oilCapacityL == this.oilCapacityL &&
          other.tireSize == this.tireSize &&
          other.engineAirFilterNo == this.engineAirFilterNo &&
          other.cabinAirFilterNo == this.cabinAirFilterNo &&
          other.sparkPlugModel == this.sparkPlugModel &&
          other.note == this.note);
}

class VehiclePartSpecsCompanion extends UpdateCompanion<VehiclePartSpec> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<int?> wiperDriverMm;
  final Value<int?> wiperPassengerMm;
  final Value<int?> wiperRearMm;
  final Value<String?> wiperAttachment;
  final Value<String?> batteryModel;
  final Value<String?> oilViscosity;
  final Value<String?> oilSpec;
  final Value<double?> oilCapacityL;
  final Value<String?> tireSize;
  final Value<String?> engineAirFilterNo;
  final Value<String?> cabinAirFilterNo;
  final Value<String?> sparkPlugModel;
  final Value<String?> note;
  final Value<int> rowid;
  const VehiclePartSpecsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.wiperDriverMm = const Value.absent(),
    this.wiperPassengerMm = const Value.absent(),
    this.wiperRearMm = const Value.absent(),
    this.wiperAttachment = const Value.absent(),
    this.batteryModel = const Value.absent(),
    this.oilViscosity = const Value.absent(),
    this.oilSpec = const Value.absent(),
    this.oilCapacityL = const Value.absent(),
    this.tireSize = const Value.absent(),
    this.engineAirFilterNo = const Value.absent(),
    this.cabinAirFilterNo = const Value.absent(),
    this.sparkPlugModel = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclePartSpecsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    this.wiperDriverMm = const Value.absent(),
    this.wiperPassengerMm = const Value.absent(),
    this.wiperRearMm = const Value.absent(),
    this.wiperAttachment = const Value.absent(),
    this.batteryModel = const Value.absent(),
    this.oilViscosity = const Value.absent(),
    this.oilSpec = const Value.absent(),
    this.oilCapacityL = const Value.absent(),
    this.tireSize = const Value.absent(),
    this.engineAirFilterNo = const Value.absent(),
    this.cabinAirFilterNo = const Value.absent(),
    this.sparkPlugModel = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId);
  static Insertable<VehiclePartSpec> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<int>? wiperDriverMm,
    Expression<int>? wiperPassengerMm,
    Expression<int>? wiperRearMm,
    Expression<String>? wiperAttachment,
    Expression<String>? batteryModel,
    Expression<String>? oilViscosity,
    Expression<String>? oilSpec,
    Expression<double>? oilCapacityL,
    Expression<String>? tireSize,
    Expression<String>? engineAirFilterNo,
    Expression<String>? cabinAirFilterNo,
    Expression<String>? sparkPlugModel,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (wiperDriverMm != null) 'wiper_driver_mm': wiperDriverMm,
      if (wiperPassengerMm != null) 'wiper_passenger_mm': wiperPassengerMm,
      if (wiperRearMm != null) 'wiper_rear_mm': wiperRearMm,
      if (wiperAttachment != null) 'wiper_attachment': wiperAttachment,
      if (batteryModel != null) 'battery_model': batteryModel,
      if (oilViscosity != null) 'oil_viscosity': oilViscosity,
      if (oilSpec != null) 'oil_spec': oilSpec,
      if (oilCapacityL != null) 'oil_capacity_l': oilCapacityL,
      if (tireSize != null) 'tire_size': tireSize,
      if (engineAirFilterNo != null) 'engine_air_filter_no': engineAirFilterNo,
      if (cabinAirFilterNo != null) 'cabin_air_filter_no': cabinAirFilterNo,
      if (sparkPlugModel != null) 'spark_plug_model': sparkPlugModel,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclePartSpecsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<int?>? wiperDriverMm,
    Value<int?>? wiperPassengerMm,
    Value<int?>? wiperRearMm,
    Value<String?>? wiperAttachment,
    Value<String?>? batteryModel,
    Value<String?>? oilViscosity,
    Value<String?>? oilSpec,
    Value<double?>? oilCapacityL,
    Value<String?>? tireSize,
    Value<String?>? engineAirFilterNo,
    Value<String?>? cabinAirFilterNo,
    Value<String?>? sparkPlugModel,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return VehiclePartSpecsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      wiperDriverMm: wiperDriverMm ?? this.wiperDriverMm,
      wiperPassengerMm: wiperPassengerMm ?? this.wiperPassengerMm,
      wiperRearMm: wiperRearMm ?? this.wiperRearMm,
      wiperAttachment: wiperAttachment ?? this.wiperAttachment,
      batteryModel: batteryModel ?? this.batteryModel,
      oilViscosity: oilViscosity ?? this.oilViscosity,
      oilSpec: oilSpec ?? this.oilSpec,
      oilCapacityL: oilCapacityL ?? this.oilCapacityL,
      tireSize: tireSize ?? this.tireSize,
      engineAirFilterNo: engineAirFilterNo ?? this.engineAirFilterNo,
      cabinAirFilterNo: cabinAirFilterNo ?? this.cabinAirFilterNo,
      sparkPlugModel: sparkPlugModel ?? this.sparkPlugModel,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (wiperDriverMm.present) {
      map['wiper_driver_mm'] = Variable<int>(wiperDriverMm.value);
    }
    if (wiperPassengerMm.present) {
      map['wiper_passenger_mm'] = Variable<int>(wiperPassengerMm.value);
    }
    if (wiperRearMm.present) {
      map['wiper_rear_mm'] = Variable<int>(wiperRearMm.value);
    }
    if (wiperAttachment.present) {
      map['wiper_attachment'] = Variable<String>(wiperAttachment.value);
    }
    if (batteryModel.present) {
      map['battery_model'] = Variable<String>(batteryModel.value);
    }
    if (oilViscosity.present) {
      map['oil_viscosity'] = Variable<String>(oilViscosity.value);
    }
    if (oilSpec.present) {
      map['oil_spec'] = Variable<String>(oilSpec.value);
    }
    if (oilCapacityL.present) {
      map['oil_capacity_l'] = Variable<double>(oilCapacityL.value);
    }
    if (tireSize.present) {
      map['tire_size'] = Variable<String>(tireSize.value);
    }
    if (engineAirFilterNo.present) {
      map['engine_air_filter_no'] = Variable<String>(engineAirFilterNo.value);
    }
    if (cabinAirFilterNo.present) {
      map['cabin_air_filter_no'] = Variable<String>(cabinAirFilterNo.value);
    }
    if (sparkPlugModel.present) {
      map['spark_plug_model'] = Variable<String>(sparkPlugModel.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclePartSpecsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('wiperDriverMm: $wiperDriverMm, ')
          ..write('wiperPassengerMm: $wiperPassengerMm, ')
          ..write('wiperRearMm: $wiperRearMm, ')
          ..write('wiperAttachment: $wiperAttachment, ')
          ..write('batteryModel: $batteryModel, ')
          ..write('oilViscosity: $oilViscosity, ')
          ..write('oilSpec: $oilSpec, ')
          ..write('oilCapacityL: $oilCapacityL, ')
          ..write('tireSize: $tireSize, ')
          ..write('engineAirFilterNo: $engineAirFilterNo, ')
          ..write('cabinAirFilterNo: $cabinAirFilterNo, ')
          ..write('sparkPlugModel: $sparkPlugModel, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OdometerReadingsTable extends OdometerReadings
    with TableInfo<$OdometerReadingsTable, OdometerReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OdometerReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<double> odometerKm = GeneratedColumn<double>(
    'odometer_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OdometerSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OdometerSource>($OdometerReadingsTable.$convertersource);
  static const VerificationMeta _sourceRecordIdMeta = const VerificationMeta(
    'sourceRecordId',
  );
  @override
  late final GeneratedColumn<String> sourceRecordId = GeneratedColumn<String>(
    'source_record_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    recordedAt,
    odometerKm,
    source,
    sourceRecordId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'odometer_readings';
  @override
  VerificationContext validateIntegrity(
    Insertable<OdometerReading> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    } else if (isInserting) {
      context.missing(_odometerKmMeta);
    }
    if (data.containsKey('source_record_id')) {
      context.handle(
        _sourceRecordIdMeta,
        sourceRecordId.isAcceptableOrUnknown(
          data['source_record_id']!,
          _sourceRecordIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OdometerReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OdometerReading(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}odometer_km'],
      )!,
      source: $OdometerReadingsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_record_id'],
      ),
    );
  }

  @override
  $OdometerReadingsTable createAlias(String alias) {
    return $OdometerReadingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OdometerSource, String, String> $convertersource =
      const EnumNameConverter<OdometerSource>(OdometerSource.values);
}

class OdometerReading extends DataClass implements Insertable<OdometerReading> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final DateTime recordedAt;
  final double odometerKm;
  final OdometerSource source;

  /// 元レコードの id。元が消えたらこの行も消す。
  final String? sourceRecordId;
  const OdometerReading({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.recordedAt,
    required this.odometerKm,
    required this.source,
    this.sourceRecordId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['odometer_km'] = Variable<double>(odometerKm);
    {
      map['source'] = Variable<String>(
        $OdometerReadingsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || sourceRecordId != null) {
      map['source_record_id'] = Variable<String>(sourceRecordId);
    }
    return map;
  }

  OdometerReadingsCompanion toCompanion(bool nullToAbsent) {
    return OdometerReadingsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      recordedAt: Value(recordedAt),
      odometerKm: Value(odometerKm),
      source: Value(source),
      sourceRecordId: sourceRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRecordId),
    );
  }

  factory OdometerReading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OdometerReading(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      odometerKm: serializer.fromJson<double>(json['odometerKm']),
      source: $OdometerReadingsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceRecordId: serializer.fromJson<String?>(json['sourceRecordId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'odometerKm': serializer.toJson<double>(odometerKm),
      'source': serializer.toJson<String>(
        $OdometerReadingsTable.$convertersource.toJson(source),
      ),
      'sourceRecordId': serializer.toJson<String?>(sourceRecordId),
    };
  }

  OdometerReading copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    DateTime? recordedAt,
    double? odometerKm,
    OdometerSource? source,
    Value<String?> sourceRecordId = const Value.absent(),
  }) => OdometerReading(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    recordedAt: recordedAt ?? this.recordedAt,
    odometerKm: odometerKm ?? this.odometerKm,
    source: source ?? this.source,
    sourceRecordId: sourceRecordId.present
        ? sourceRecordId.value
        : this.sourceRecordId,
  );
  OdometerReading copyWithCompanion(OdometerReadingsCompanion data) {
    return OdometerReading(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      source: data.source.present ? data.source.value : this.source,
      sourceRecordId: data.sourceRecordId.present
          ? data.sourceRecordId.value
          : this.sourceRecordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OdometerReading(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('source: $source, ')
          ..write('sourceRecordId: $sourceRecordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    recordedAt,
    odometerKm,
    source,
    sourceRecordId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OdometerReading &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.recordedAt == this.recordedAt &&
          other.odometerKm == this.odometerKm &&
          other.source == this.source &&
          other.sourceRecordId == this.sourceRecordId);
}

class OdometerReadingsCompanion extends UpdateCompanion<OdometerReading> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<DateTime> recordedAt;
  final Value<double> odometerKm;
  final Value<OdometerSource> source;
  final Value<String?> sourceRecordId;
  final Value<int> rowid;
  const OdometerReadingsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceRecordId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OdometerReadingsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required DateTime recordedAt,
    required double odometerKm,
    required OdometerSource source,
    this.sourceRecordId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       recordedAt = Value(recordedAt),
       odometerKm = Value(odometerKm),
       source = Value(source);
  static Insertable<OdometerReading> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<DateTime>? recordedAt,
    Expression<double>? odometerKm,
    Expression<String>? source,
    Expression<String>? sourceRecordId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (source != null) 'source': source,
      if (sourceRecordId != null) 'source_record_id': sourceRecordId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OdometerReadingsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<DateTime>? recordedAt,
    Value<double>? odometerKm,
    Value<OdometerSource>? source,
    Value<String?>? sourceRecordId,
    Value<int>? rowid,
  }) {
    return OdometerReadingsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      recordedAt: recordedAt ?? this.recordedAt,
      odometerKm: odometerKm ?? this.odometerKm,
      source: source ?? this.source,
      sourceRecordId: sourceRecordId ?? this.sourceRecordId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<double>(odometerKm.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $OdometerReadingsTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceRecordId.present) {
      map['source_record_id'] = Variable<String>(sourceRecordId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OdometerReadingsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('source: $source, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FuelRecordsTable extends FuelRecords
    with TableInfo<$FuelRecordsTable, FuelRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _filledAtMeta = const VerificationMeta(
    'filledAt',
  );
  @override
  late final GeneratedColumn<DateTime> filledAt = GeneratedColumn<DateTime>(
    'filled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<double> odometerKm = GeneratedColumn<double>(
    'odometer_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<int> totalCost = GeneratedColumn<int>(
    'total_cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFullTankMeta = const VerificationMeta(
    'isFullTank',
  );
  @override
  late final GeneratedColumn<bool> isFullTank = GeneratedColumn<bool>(
    'is_full_tank',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_full_tank" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _missedPreviousMeta = const VerificationMeta(
    'missedPrevious',
  );
  @override
  late final GeneratedColumn<bool> missedPrevious = GeneratedColumn<bool>(
    'missed_previous',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("missed_previous" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _stationNameMeta = const VerificationMeta(
    'stationName',
  );
  @override
  late final GeneratedColumn<String> stationName = GeneratedColumn<String>(
    'station_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    filledAt,
    odometerKm,
    volume,
    unitPrice,
    totalCost,
    isFullTank,
    missedPrevious,
    stationName,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('filled_at')) {
      context.handle(
        _filledAtMeta,
        filledAt.isAcceptableOrUnknown(data['filled_at']!, _filledAtMeta),
      );
    } else if (isInserting) {
      context.missing(_filledAtMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    } else if (isInserting) {
      context.missing(_odometerKmMeta);
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    }
    if (data.containsKey('is_full_tank')) {
      context.handle(
        _isFullTankMeta,
        isFullTank.isAcceptableOrUnknown(
          data['is_full_tank']!,
          _isFullTankMeta,
        ),
      );
    }
    if (data.containsKey('missed_previous')) {
      context.handle(
        _missedPreviousMeta,
        missedPrevious.isAcceptableOrUnknown(
          data['missed_previous']!,
          _missedPreviousMeta,
        ),
      );
    }
    if (data.containsKey('station_name')) {
      context.handle(
        _stationNameMeta,
        stationName.isAcceptableOrUnknown(
          data['station_name']!,
          _stationNameMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FuelRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      filledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}filled_at'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}odometer_km'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      ),
      totalCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cost'],
      ),
      isFullTank: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_full_tank'],
      )!,
      missedPrevious: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}missed_previous'],
      )!,
      stationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_name'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $FuelRecordsTable createAlias(String alias) {
    return $FuelRecordsTable(attachedDatabase, alias);
  }
}

class FuelRecord extends DataClass implements Insertable<FuelRecord> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final DateTime filledAt;
  final double odometerKm;

  /// 給油量（L）。EV は kWh。
  final double volume;
  final double? unitPrice;

  /// 支払金額（円）。端数処理の都合で `unitPrice * volume` と一致しないことが
  /// あるため、集計では常にこちらを正とする。
  final int? totalCost;

  /// 満タン給油か。燃費計算の基準になる。
  final bool isFullTank;

  /// 前回の給油を記録し忘れた。true ならこの区間の燃費を無効化する。
  final bool missedPrevious;
  final String? stationName;
  final String? note;
  const FuelRecord({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.filledAt,
    required this.odometerKm,
    required this.volume,
    this.unitPrice,
    this.totalCost,
    required this.isFullTank,
    required this.missedPrevious,
    this.stationName,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['filled_at'] = Variable<DateTime>(filledAt);
    map['odometer_km'] = Variable<double>(odometerKm);
    map['volume'] = Variable<double>(volume);
    if (!nullToAbsent || unitPrice != null) {
      map['unit_price'] = Variable<double>(unitPrice);
    }
    if (!nullToAbsent || totalCost != null) {
      map['total_cost'] = Variable<int>(totalCost);
    }
    map['is_full_tank'] = Variable<bool>(isFullTank);
    map['missed_previous'] = Variable<bool>(missedPrevious);
    if (!nullToAbsent || stationName != null) {
      map['station_name'] = Variable<String>(stationName);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  FuelRecordsCompanion toCompanion(bool nullToAbsent) {
    return FuelRecordsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      filledAt: Value(filledAt),
      odometerKm: Value(odometerKm),
      volume: Value(volume),
      unitPrice: unitPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPrice),
      totalCost: totalCost == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCost),
      isFullTank: Value(isFullTank),
      missedPrevious: Value(missedPrevious),
      stationName: stationName == null && nullToAbsent
          ? const Value.absent()
          : Value(stationName),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory FuelRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelRecord(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      filledAt: serializer.fromJson<DateTime>(json['filledAt']),
      odometerKm: serializer.fromJson<double>(json['odometerKm']),
      volume: serializer.fromJson<double>(json['volume']),
      unitPrice: serializer.fromJson<double?>(json['unitPrice']),
      totalCost: serializer.fromJson<int?>(json['totalCost']),
      isFullTank: serializer.fromJson<bool>(json['isFullTank']),
      missedPrevious: serializer.fromJson<bool>(json['missedPrevious']),
      stationName: serializer.fromJson<String?>(json['stationName']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'filledAt': serializer.toJson<DateTime>(filledAt),
      'odometerKm': serializer.toJson<double>(odometerKm),
      'volume': serializer.toJson<double>(volume),
      'unitPrice': serializer.toJson<double?>(unitPrice),
      'totalCost': serializer.toJson<int?>(totalCost),
      'isFullTank': serializer.toJson<bool>(isFullTank),
      'missedPrevious': serializer.toJson<bool>(missedPrevious),
      'stationName': serializer.toJson<String?>(stationName),
      'note': serializer.toJson<String?>(note),
    };
  }

  FuelRecord copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    DateTime? filledAt,
    double? odometerKm,
    double? volume,
    Value<double?> unitPrice = const Value.absent(),
    Value<int?> totalCost = const Value.absent(),
    bool? isFullTank,
    bool? missedPrevious,
    Value<String?> stationName = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => FuelRecord(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    filledAt: filledAt ?? this.filledAt,
    odometerKm: odometerKm ?? this.odometerKm,
    volume: volume ?? this.volume,
    unitPrice: unitPrice.present ? unitPrice.value : this.unitPrice,
    totalCost: totalCost.present ? totalCost.value : this.totalCost,
    isFullTank: isFullTank ?? this.isFullTank,
    missedPrevious: missedPrevious ?? this.missedPrevious,
    stationName: stationName.present ? stationName.value : this.stationName,
    note: note.present ? note.value : this.note,
  );
  FuelRecord copyWithCompanion(FuelRecordsCompanion data) {
    return FuelRecord(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      filledAt: data.filledAt.present ? data.filledAt.value : this.filledAt,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      volume: data.volume.present ? data.volume.value : this.volume,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      isFullTank: data.isFullTank.present
          ? data.isFullTank.value
          : this.isFullTank,
      missedPrevious: data.missedPrevious.present
          ? data.missedPrevious.value
          : this.missedPrevious,
      stationName: data.stationName.present
          ? data.stationName.value
          : this.stationName,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelRecord(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('filledAt: $filledAt, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('volume: $volume, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('totalCost: $totalCost, ')
          ..write('isFullTank: $isFullTank, ')
          ..write('missedPrevious: $missedPrevious, ')
          ..write('stationName: $stationName, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    filledAt,
    odometerKm,
    volume,
    unitPrice,
    totalCost,
    isFullTank,
    missedPrevious,
    stationName,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelRecord &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.filledAt == this.filledAt &&
          other.odometerKm == this.odometerKm &&
          other.volume == this.volume &&
          other.unitPrice == this.unitPrice &&
          other.totalCost == this.totalCost &&
          other.isFullTank == this.isFullTank &&
          other.missedPrevious == this.missedPrevious &&
          other.stationName == this.stationName &&
          other.note == this.note);
}

class FuelRecordsCompanion extends UpdateCompanion<FuelRecord> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<DateTime> filledAt;
  final Value<double> odometerKm;
  final Value<double> volume;
  final Value<double?> unitPrice;
  final Value<int?> totalCost;
  final Value<bool> isFullTank;
  final Value<bool> missedPrevious;
  final Value<String?> stationName;
  final Value<String?> note;
  final Value<int> rowid;
  const FuelRecordsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.filledAt = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.volume = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.isFullTank = const Value.absent(),
    this.missedPrevious = const Value.absent(),
    this.stationName = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FuelRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required DateTime filledAt,
    required double odometerKm,
    required double volume,
    this.unitPrice = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.isFullTank = const Value.absent(),
    this.missedPrevious = const Value.absent(),
    this.stationName = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       filledAt = Value(filledAt),
       odometerKm = Value(odometerKm),
       volume = Value(volume);
  static Insertable<FuelRecord> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<DateTime>? filledAt,
    Expression<double>? odometerKm,
    Expression<double>? volume,
    Expression<double>? unitPrice,
    Expression<int>? totalCost,
    Expression<bool>? isFullTank,
    Expression<bool>? missedPrevious,
    Expression<String>? stationName,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (filledAt != null) 'filled_at': filledAt,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (volume != null) 'volume': volume,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (totalCost != null) 'total_cost': totalCost,
      if (isFullTank != null) 'is_full_tank': isFullTank,
      if (missedPrevious != null) 'missed_previous': missedPrevious,
      if (stationName != null) 'station_name': stationName,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FuelRecordsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<DateTime>? filledAt,
    Value<double>? odometerKm,
    Value<double>? volume,
    Value<double?>? unitPrice,
    Value<int?>? totalCost,
    Value<bool>? isFullTank,
    Value<bool>? missedPrevious,
    Value<String?>? stationName,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return FuelRecordsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      filledAt: filledAt ?? this.filledAt,
      odometerKm: odometerKm ?? this.odometerKm,
      volume: volume ?? this.volume,
      unitPrice: unitPrice ?? this.unitPrice,
      totalCost: totalCost ?? this.totalCost,
      isFullTank: isFullTank ?? this.isFullTank,
      missedPrevious: missedPrevious ?? this.missedPrevious,
      stationName: stationName ?? this.stationName,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (filledAt.present) {
      map['filled_at'] = Variable<DateTime>(filledAt.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<double>(odometerKm.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<int>(totalCost.value);
    }
    if (isFullTank.present) {
      map['is_full_tank'] = Variable<bool>(isFullTank.value);
    }
    if (missedPrevious.present) {
      map['missed_previous'] = Variable<bool>(missedPrevious.value);
    }
    if (stationName.present) {
      map['station_name'] = Variable<String>(stationName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FuelRecordsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('filledAt: $filledAt, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('volume: $volume, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('totalCost: $totalCost, ')
          ..write('isFullTank: $isFullTank, ')
          ..write('missedPrevious: $missedPrevious, ')
          ..write('stationName: $stationName, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceItemsTable extends MaintenanceItems
    with TableInfo<$MaintenanceItemsTable, MaintenanceItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MaintenanceCategory, String>
  category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MaintenanceCategory>(
        $MaintenanceItemsTable.$convertercategory,
      );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalKmMeta = const VerificationMeta(
    'intervalKm',
  );
  @override
  late final GeneratedColumn<double> intervalKm = GeneratedColumn<double>(
    'interval_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalMonthsMeta = const VerificationMeta(
    'intervalMonths',
  );
  @override
  late final GeneratedColumn<int> intervalMonths = GeneratedColumn<int>(
    'interval_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReplacedDateMeta = const VerificationMeta(
    'lastReplacedDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastReplacedDate =
      GeneratedColumn<DateTime>(
        'last_replaced_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastReplacedOdometerKmMeta =
      const VerificationMeta('lastReplacedOdometerKm');
  @override
  late final GeneratedColumn<double> lastReplacedOdometerKm =
      GeneratedColumn<double>(
        'last_replaced_odometer_km',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    category,
    customName,
    intervalKm,
    intervalMonths,
    lastReplacedDate,
    lastReplacedOdometerKm,
    isEnabled,
    sortOrder,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('interval_km')) {
      context.handle(
        _intervalKmMeta,
        intervalKm.isAcceptableOrUnknown(data['interval_km']!, _intervalKmMeta),
      );
    }
    if (data.containsKey('interval_months')) {
      context.handle(
        _intervalMonthsMeta,
        intervalMonths.isAcceptableOrUnknown(
          data['interval_months']!,
          _intervalMonthsMeta,
        ),
      );
    }
    if (data.containsKey('last_replaced_date')) {
      context.handle(
        _lastReplacedDateMeta,
        lastReplacedDate.isAcceptableOrUnknown(
          data['last_replaced_date']!,
          _lastReplacedDateMeta,
        ),
      );
    }
    if (data.containsKey('last_replaced_odometer_km')) {
      context.handle(
        _lastReplacedOdometerKmMeta,
        lastReplacedOdometerKm.isAcceptableOrUnknown(
          data['last_replaced_odometer_km']!,
          _lastReplacedOdometerKmMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      category: $MaintenanceItemsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      intervalKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interval_km'],
      ),
      intervalMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_months'],
      ),
      lastReplacedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_replaced_date'],
      ),
      lastReplacedOdometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_replaced_odometer_km'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $MaintenanceItemsTable createAlias(String alias) {
    return $MaintenanceItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MaintenanceCategory, String, String>
  $convertercategory = const EnumNameConverter<MaintenanceCategory>(
    MaintenanceCategory.values,
  );
}

class MaintenanceItem extends DataClass implements Insertable<MaintenanceItem> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final MaintenanceCategory category;

  /// `category == custom` のときの名称。
  final String? customName;

  /// 交換間隔（km）。null なら距離基準なし。
  final double? intervalKm;

  /// 交換間隔（月）。null なら期間基準なし。
  /// [intervalKm] と両方 null なら「記録のみ・期限判定なし」。
  final int? intervalMonths;
  final DateTime? lastReplacedDate;
  final double? lastReplacedOdometerKm;
  final bool isEnabled;
  final int sortOrder;
  final String? note;
  const MaintenanceItem({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.category,
    this.customName,
    this.intervalKm,
    this.intervalMonths,
    this.lastReplacedDate,
    this.lastReplacedOdometerKm,
    required this.isEnabled,
    required this.sortOrder,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    {
      map['category'] = Variable<String>(
        $MaintenanceItemsTable.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    if (!nullToAbsent || intervalKm != null) {
      map['interval_km'] = Variable<double>(intervalKm);
    }
    if (!nullToAbsent || intervalMonths != null) {
      map['interval_months'] = Variable<int>(intervalMonths);
    }
    if (!nullToAbsent || lastReplacedDate != null) {
      map['last_replaced_date'] = Variable<DateTime>(lastReplacedDate);
    }
    if (!nullToAbsent || lastReplacedOdometerKm != null) {
      map['last_replaced_odometer_km'] = Variable<double>(
        lastReplacedOdometerKm,
      );
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  MaintenanceItemsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceItemsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      category: Value(category),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      intervalKm: intervalKm == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalKm),
      intervalMonths: intervalMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalMonths),
      lastReplacedDate: lastReplacedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReplacedDate),
      lastReplacedOdometerKm: lastReplacedOdometerKm == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReplacedOdometerKm),
      isEnabled: Value(isEnabled),
      sortOrder: Value(sortOrder),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory MaintenanceItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceItem(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      category: $MaintenanceItemsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      customName: serializer.fromJson<String?>(json['customName']),
      intervalKm: serializer.fromJson<double?>(json['intervalKm']),
      intervalMonths: serializer.fromJson<int?>(json['intervalMonths']),
      lastReplacedDate: serializer.fromJson<DateTime?>(
        json['lastReplacedDate'],
      ),
      lastReplacedOdometerKm: serializer.fromJson<double?>(
        json['lastReplacedOdometerKm'],
      ),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'category': serializer.toJson<String>(
        $MaintenanceItemsTable.$convertercategory.toJson(category),
      ),
      'customName': serializer.toJson<String?>(customName),
      'intervalKm': serializer.toJson<double?>(intervalKm),
      'intervalMonths': serializer.toJson<int?>(intervalMonths),
      'lastReplacedDate': serializer.toJson<DateTime?>(lastReplacedDate),
      'lastReplacedOdometerKm': serializer.toJson<double?>(
        lastReplacedOdometerKm,
      ),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'note': serializer.toJson<String?>(note),
    };
  }

  MaintenanceItem copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    MaintenanceCategory? category,
    Value<String?> customName = const Value.absent(),
    Value<double?> intervalKm = const Value.absent(),
    Value<int?> intervalMonths = const Value.absent(),
    Value<DateTime?> lastReplacedDate = const Value.absent(),
    Value<double?> lastReplacedOdometerKm = const Value.absent(),
    bool? isEnabled,
    int? sortOrder,
    Value<String?> note = const Value.absent(),
  }) => MaintenanceItem(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    category: category ?? this.category,
    customName: customName.present ? customName.value : this.customName,
    intervalKm: intervalKm.present ? intervalKm.value : this.intervalKm,
    intervalMonths: intervalMonths.present
        ? intervalMonths.value
        : this.intervalMonths,
    lastReplacedDate: lastReplacedDate.present
        ? lastReplacedDate.value
        : this.lastReplacedDate,
    lastReplacedOdometerKm: lastReplacedOdometerKm.present
        ? lastReplacedOdometerKm.value
        : this.lastReplacedOdometerKm,
    isEnabled: isEnabled ?? this.isEnabled,
    sortOrder: sortOrder ?? this.sortOrder,
    note: note.present ? note.value : this.note,
  );
  MaintenanceItem copyWithCompanion(MaintenanceItemsCompanion data) {
    return MaintenanceItem(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      category: data.category.present ? data.category.value : this.category,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      intervalKm: data.intervalKm.present
          ? data.intervalKm.value
          : this.intervalKm,
      intervalMonths: data.intervalMonths.present
          ? data.intervalMonths.value
          : this.intervalMonths,
      lastReplacedDate: data.lastReplacedDate.present
          ? data.lastReplacedDate.value
          : this.lastReplacedDate,
      lastReplacedOdometerKm: data.lastReplacedOdometerKm.present
          ? data.lastReplacedOdometerKm.value
          : this.lastReplacedOdometerKm,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceItem(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('category: $category, ')
          ..write('customName: $customName, ')
          ..write('intervalKm: $intervalKm, ')
          ..write('intervalMonths: $intervalMonths, ')
          ..write('lastReplacedDate: $lastReplacedDate, ')
          ..write('lastReplacedOdometerKm: $lastReplacedOdometerKm, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    category,
    customName,
    intervalKm,
    intervalMonths,
    lastReplacedDate,
    lastReplacedOdometerKm,
    isEnabled,
    sortOrder,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceItem &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.category == this.category &&
          other.customName == this.customName &&
          other.intervalKm == this.intervalKm &&
          other.intervalMonths == this.intervalMonths &&
          other.lastReplacedDate == this.lastReplacedDate &&
          other.lastReplacedOdometerKm == this.lastReplacedOdometerKm &&
          other.isEnabled == this.isEnabled &&
          other.sortOrder == this.sortOrder &&
          other.note == this.note);
}

class MaintenanceItemsCompanion extends UpdateCompanion<MaintenanceItem> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<MaintenanceCategory> category;
  final Value<String?> customName;
  final Value<double?> intervalKm;
  final Value<int?> intervalMonths;
  final Value<DateTime?> lastReplacedDate;
  final Value<double?> lastReplacedOdometerKm;
  final Value<bool> isEnabled;
  final Value<int> sortOrder;
  final Value<String?> note;
  final Value<int> rowid;
  const MaintenanceItemsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.category = const Value.absent(),
    this.customName = const Value.absent(),
    this.intervalKm = const Value.absent(),
    this.intervalMonths = const Value.absent(),
    this.lastReplacedDate = const Value.absent(),
    this.lastReplacedOdometerKm = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceItemsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required MaintenanceCategory category,
    this.customName = const Value.absent(),
    this.intervalKm = const Value.absent(),
    this.intervalMonths = const Value.absent(),
    this.lastReplacedDate = const Value.absent(),
    this.lastReplacedOdometerKm = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       category = Value(category);
  static Insertable<MaintenanceItem> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<String>? category,
    Expression<String>? customName,
    Expression<double>? intervalKm,
    Expression<int>? intervalMonths,
    Expression<DateTime>? lastReplacedDate,
    Expression<double>? lastReplacedOdometerKm,
    Expression<bool>? isEnabled,
    Expression<int>? sortOrder,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (category != null) 'category': category,
      if (customName != null) 'custom_name': customName,
      if (intervalKm != null) 'interval_km': intervalKm,
      if (intervalMonths != null) 'interval_months': intervalMonths,
      if (lastReplacedDate != null) 'last_replaced_date': lastReplacedDate,
      if (lastReplacedOdometerKm != null)
        'last_replaced_odometer_km': lastReplacedOdometerKm,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceItemsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<MaintenanceCategory>? category,
    Value<String?>? customName,
    Value<double?>? intervalKm,
    Value<int?>? intervalMonths,
    Value<DateTime?>? lastReplacedDate,
    Value<double?>? lastReplacedOdometerKm,
    Value<bool>? isEnabled,
    Value<int>? sortOrder,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return MaintenanceItemsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      category: category ?? this.category,
      customName: customName ?? this.customName,
      intervalKm: intervalKm ?? this.intervalKm,
      intervalMonths: intervalMonths ?? this.intervalMonths,
      lastReplacedDate: lastReplacedDate ?? this.lastReplacedDate,
      lastReplacedOdometerKm:
          lastReplacedOdometerKm ?? this.lastReplacedOdometerKm,
      isEnabled: isEnabled ?? this.isEnabled,
      sortOrder: sortOrder ?? this.sortOrder,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $MaintenanceItemsTable.$convertercategory.toSql(category.value),
      );
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (intervalKm.present) {
      map['interval_km'] = Variable<double>(intervalKm.value);
    }
    if (intervalMonths.present) {
      map['interval_months'] = Variable<int>(intervalMonths.value);
    }
    if (lastReplacedDate.present) {
      map['last_replaced_date'] = Variable<DateTime>(lastReplacedDate.value);
    }
    if (lastReplacedOdometerKm.present) {
      map['last_replaced_odometer_km'] = Variable<double>(
        lastReplacedOdometerKm.value,
      );
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceItemsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('category: $category, ')
          ..write('customName: $customName, ')
          ..write('intervalKm: $intervalKm, ')
          ..write('intervalMonths: $intervalMonths, ')
          ..write('lastReplacedDate: $lastReplacedDate, ')
          ..write('lastReplacedOdometerKm: $lastReplacedOdometerKm, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceRecordsTable extends MaintenanceRecords
    with TableInfo<$MaintenanceRecordsTable, MaintenanceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _maintenanceItemIdMeta = const VerificationMeta(
    'maintenanceItemId',
  );
  @override
  late final GeneratedColumn<String> maintenanceItemId =
      GeneratedColumn<String>(
        'maintenance_item_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES maintenance_items (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _performedAtMeta = const VerificationMeta(
    'performedAt',
  );
  @override
  late final GeneratedColumn<DateTime> performedAt = GeneratedColumn<DateTime>(
    'performed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerKmMeta = const VerificationMeta(
    'odometerKm',
  );
  @override
  late final GeneratedColumn<double> odometerKm = GeneratedColumn<double>(
    'odometer_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  @override
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDiyMeta = const VerificationMeta('isDiy');
  @override
  late final GeneratedColumn<bool> isDiy = GeneratedColumn<bool>(
    'is_diy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_diy" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _photoPathsMeta = const VerificationMeta(
    'photoPaths',
  );
  @override
  late final GeneratedColumn<String> photoPaths = GeneratedColumn<String>(
    'photo_paths',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    maintenanceItemId,
    performedAt,
    odometerKm,
    title,
    detail,
    cost,
    shopName,
    isDiy,
    photoPaths,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('maintenance_item_id')) {
      context.handle(
        _maintenanceItemIdMeta,
        maintenanceItemId.isAcceptableOrUnknown(
          data['maintenance_item_id']!,
          _maintenanceItemIdMeta,
        ),
      );
    }
    if (data.containsKey('performed_at')) {
      context.handle(
        _performedAtMeta,
        performedAt.isAcceptableOrUnknown(
          data['performed_at']!,
          _performedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedAtMeta);
    }
    if (data.containsKey('odometer_km')) {
      context.handle(
        _odometerKmMeta,
        odometerKm.isAcceptableOrUnknown(data['odometer_km']!, _odometerKmMeta),
      );
    } else if (isInserting) {
      context.missing(_odometerKmMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    }
    if (data.containsKey('is_diy')) {
      context.handle(
        _isDiyMeta,
        isDiy.isAcceptableOrUnknown(data['is_diy']!, _isDiyMeta),
      );
    }
    if (data.containsKey('photo_paths')) {
      context.handle(
        _photoPathsMeta,
        photoPaths.isAcceptableOrUnknown(data['photo_paths']!, _photoPathsMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      maintenanceItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}maintenance_item_id'],
      ),
      performedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}performed_at'],
      )!,
      odometerKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}odometer_km'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      ),
      isDiy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_diy'],
      )!,
      photoPaths: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_paths'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $MaintenanceRecordsTable createAlias(String alias) {
    return $MaintenanceRecordsTable(attachedDatabase, alias);
  }
}

class MaintenanceRecord extends DataClass
    implements Insertable<MaintenanceRecord> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;

  /// 対象の消耗品。指定すると保存時に最終交換情報を更新する。
  final String? maintenanceItemId;
  final DateTime performedAt;
  final double odometerKm;
  final String title;
  final String? detail;
  final int? cost;
  final String? shopName;
  final bool isDiy;

  /// 画像パスの JSON 配列。
  final String? photoPaths;
  final String? note;
  const MaintenanceRecord({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    this.maintenanceItemId,
    required this.performedAt,
    required this.odometerKm,
    required this.title,
    this.detail,
    this.cost,
    this.shopName,
    required this.isDiy,
    this.photoPaths,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    if (!nullToAbsent || maintenanceItemId != null) {
      map['maintenance_item_id'] = Variable<String>(maintenanceItemId);
    }
    map['performed_at'] = Variable<DateTime>(performedAt);
    map['odometer_km'] = Variable<double>(odometerKm);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || shopName != null) {
      map['shop_name'] = Variable<String>(shopName);
    }
    map['is_diy'] = Variable<bool>(isDiy);
    if (!nullToAbsent || photoPaths != null) {
      map['photo_paths'] = Variable<String>(photoPaths);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  MaintenanceRecordsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceRecordsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      maintenanceItemId: maintenanceItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(maintenanceItemId),
      performedAt: Value(performedAt),
      odometerKm: Value(odometerKm),
      title: Value(title),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      shopName: shopName == null && nullToAbsent
          ? const Value.absent()
          : Value(shopName),
      isDiy: Value(isDiy),
      photoPaths: photoPaths == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPaths),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory MaintenanceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceRecord(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      maintenanceItemId: serializer.fromJson<String?>(
        json['maintenanceItemId'],
      ),
      performedAt: serializer.fromJson<DateTime>(json['performedAt']),
      odometerKm: serializer.fromJson<double>(json['odometerKm']),
      title: serializer.fromJson<String>(json['title']),
      detail: serializer.fromJson<String?>(json['detail']),
      cost: serializer.fromJson<int?>(json['cost']),
      shopName: serializer.fromJson<String?>(json['shopName']),
      isDiy: serializer.fromJson<bool>(json['isDiy']),
      photoPaths: serializer.fromJson<String?>(json['photoPaths']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'maintenanceItemId': serializer.toJson<String?>(maintenanceItemId),
      'performedAt': serializer.toJson<DateTime>(performedAt),
      'odometerKm': serializer.toJson<double>(odometerKm),
      'title': serializer.toJson<String>(title),
      'detail': serializer.toJson<String?>(detail),
      'cost': serializer.toJson<int?>(cost),
      'shopName': serializer.toJson<String?>(shopName),
      'isDiy': serializer.toJson<bool>(isDiy),
      'photoPaths': serializer.toJson<String?>(photoPaths),
      'note': serializer.toJson<String?>(note),
    };
  }

  MaintenanceRecord copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    Value<String?> maintenanceItemId = const Value.absent(),
    DateTime? performedAt,
    double? odometerKm,
    String? title,
    Value<String?> detail = const Value.absent(),
    Value<int?> cost = const Value.absent(),
    Value<String?> shopName = const Value.absent(),
    bool? isDiy,
    Value<String?> photoPaths = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => MaintenanceRecord(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    maintenanceItemId: maintenanceItemId.present
        ? maintenanceItemId.value
        : this.maintenanceItemId,
    performedAt: performedAt ?? this.performedAt,
    odometerKm: odometerKm ?? this.odometerKm,
    title: title ?? this.title,
    detail: detail.present ? detail.value : this.detail,
    cost: cost.present ? cost.value : this.cost,
    shopName: shopName.present ? shopName.value : this.shopName,
    isDiy: isDiy ?? this.isDiy,
    photoPaths: photoPaths.present ? photoPaths.value : this.photoPaths,
    note: note.present ? note.value : this.note,
  );
  MaintenanceRecord copyWithCompanion(MaintenanceRecordsCompanion data) {
    return MaintenanceRecord(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      maintenanceItemId: data.maintenanceItemId.present
          ? data.maintenanceItemId.value
          : this.maintenanceItemId,
      performedAt: data.performedAt.present
          ? data.performedAt.value
          : this.performedAt,
      odometerKm: data.odometerKm.present
          ? data.odometerKm.value
          : this.odometerKm,
      title: data.title.present ? data.title.value : this.title,
      detail: data.detail.present ? data.detail.value : this.detail,
      cost: data.cost.present ? data.cost.value : this.cost,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      isDiy: data.isDiy.present ? data.isDiy.value : this.isDiy,
      photoPaths: data.photoPaths.present
          ? data.photoPaths.value
          : this.photoPaths,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceRecord(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('maintenanceItemId: $maintenanceItemId, ')
          ..write('performedAt: $performedAt, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('cost: $cost, ')
          ..write('shopName: $shopName, ')
          ..write('isDiy: $isDiy, ')
          ..write('photoPaths: $photoPaths, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    maintenanceItemId,
    performedAt,
    odometerKm,
    title,
    detail,
    cost,
    shopName,
    isDiy,
    photoPaths,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceRecord &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.maintenanceItemId == this.maintenanceItemId &&
          other.performedAt == this.performedAt &&
          other.odometerKm == this.odometerKm &&
          other.title == this.title &&
          other.detail == this.detail &&
          other.cost == this.cost &&
          other.shopName == this.shopName &&
          other.isDiy == this.isDiy &&
          other.photoPaths == this.photoPaths &&
          other.note == this.note);
}

class MaintenanceRecordsCompanion extends UpdateCompanion<MaintenanceRecord> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<String?> maintenanceItemId;
  final Value<DateTime> performedAt;
  final Value<double> odometerKm;
  final Value<String> title;
  final Value<String?> detail;
  final Value<int?> cost;
  final Value<String?> shopName;
  final Value<bool> isDiy;
  final Value<String?> photoPaths;
  final Value<String?> note;
  final Value<int> rowid;
  const MaintenanceRecordsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.maintenanceItemId = const Value.absent(),
    this.performedAt = const Value.absent(),
    this.odometerKm = const Value.absent(),
    this.title = const Value.absent(),
    this.detail = const Value.absent(),
    this.cost = const Value.absent(),
    this.shopName = const Value.absent(),
    this.isDiy = const Value.absent(),
    this.photoPaths = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    this.maintenanceItemId = const Value.absent(),
    required DateTime performedAt,
    required double odometerKm,
    required String title,
    this.detail = const Value.absent(),
    this.cost = const Value.absent(),
    this.shopName = const Value.absent(),
    this.isDiy = const Value.absent(),
    this.photoPaths = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       performedAt = Value(performedAt),
       odometerKm = Value(odometerKm),
       title = Value(title);
  static Insertable<MaintenanceRecord> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<String>? maintenanceItemId,
    Expression<DateTime>? performedAt,
    Expression<double>? odometerKm,
    Expression<String>? title,
    Expression<String>? detail,
    Expression<int>? cost,
    Expression<String>? shopName,
    Expression<bool>? isDiy,
    Expression<String>? photoPaths,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (maintenanceItemId != null) 'maintenance_item_id': maintenanceItemId,
      if (performedAt != null) 'performed_at': performedAt,
      if (odometerKm != null) 'odometer_km': odometerKm,
      if (title != null) 'title': title,
      if (detail != null) 'detail': detail,
      if (cost != null) 'cost': cost,
      if (shopName != null) 'shop_name': shopName,
      if (isDiy != null) 'is_diy': isDiy,
      if (photoPaths != null) 'photo_paths': photoPaths,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceRecordsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<String?>? maintenanceItemId,
    Value<DateTime>? performedAt,
    Value<double>? odometerKm,
    Value<String>? title,
    Value<String?>? detail,
    Value<int?>? cost,
    Value<String?>? shopName,
    Value<bool>? isDiy,
    Value<String?>? photoPaths,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return MaintenanceRecordsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      maintenanceItemId: maintenanceItemId ?? this.maintenanceItemId,
      performedAt: performedAt ?? this.performedAt,
      odometerKm: odometerKm ?? this.odometerKm,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      cost: cost ?? this.cost,
      shopName: shopName ?? this.shopName,
      isDiy: isDiy ?? this.isDiy,
      photoPaths: photoPaths ?? this.photoPaths,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (maintenanceItemId.present) {
      map['maintenance_item_id'] = Variable<String>(maintenanceItemId.value);
    }
    if (performedAt.present) {
      map['performed_at'] = Variable<DateTime>(performedAt.value);
    }
    if (odometerKm.present) {
      map['odometer_km'] = Variable<double>(odometerKm.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (isDiy.present) {
      map['is_diy'] = Variable<bool>(isDiy.value);
    }
    if (photoPaths.present) {
      map['photo_paths'] = Variable<String>(photoPaths.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('maintenanceItemId: $maintenanceItemId, ')
          ..write('performedAt: $performedAt, ')
          ..write('odometerKm: $odometerKm, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('cost: $cost, ')
          ..write('shopName: $shopName, ')
          ..write('isDiy: $isDiy, ')
          ..write('photoPaths: $photoPaths, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartPresetsTable extends PartPresets
    with TableInfo<$PartPresetsTable, PartPreset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartPresetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _maintenanceItemIdMeta = const VerificationMeta(
    'maintenanceItemId',
  );
  @override
  late final GeneratedColumn<String> maintenanceItemId =
      GeneratedColumn<String>(
        'maintenance_item_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES maintenance_items (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  @override
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partNumberMeta = const VerificationMeta(
    'partNumber',
  );
  @override
  late final GeneratedColumn<String> partNumber = GeneratedColumn<String>(
    'part_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPreferredMeta = const VerificationMeta(
    'isPreferred',
  );
  @override
  late final GeneratedColumn<bool> isPreferred = GeneratedColumn<bool>(
    'is_preferred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_preferred" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    maintenanceItemId,
    title,
    url,
    shopName,
    partNumber,
    price,
    note,
    isPreferred,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'part_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartPreset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('maintenance_item_id')) {
      context.handle(
        _maintenanceItemIdMeta,
        maintenanceItemId.isAcceptableOrUnknown(
          data['maintenance_item_id']!,
          _maintenanceItemIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    }
    if (data.containsKey('part_number')) {
      context.handle(
        _partNumberMeta,
        partNumber.isAcceptableOrUnknown(data['part_number']!, _partNumberMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_preferred')) {
      context.handle(
        _isPreferredMeta,
        isPreferred.isAcceptableOrUnknown(
          data['is_preferred']!,
          _isPreferredMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartPreset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartPreset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      maintenanceItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}maintenance_item_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      ),
      partNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_number'],
      ),
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      isPreferred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_preferred'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $PartPresetsTable createAlias(String alias) {
    return $PartPresetsTable(attachedDatabase, alias);
  }
}

class PartPreset extends DataClass implements Insertable<PartPreset> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;

  /// 紐づく消耗品。null なら車両全体のメモ。
  final String? maintenanceItemId;

  /// 部品の名前（例: `モービル1 0W-20`）。
  final String title;

  /// 購入先の URL。
  final String? url;

  /// 購入先の名前（例: `オートバックス`、`Amazon`）。
  final String? shopName;

  /// 型番・品番。
  final String? partNumber;
  final int? price;

  /// 「冬場はこれを使う」のような使い分けのメモ。
  final String? note;

  /// 第一候補。一覧と交換時の提案で優先する。
  final bool isPreferred;
  final int sortOrder;
  const PartPreset({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    this.maintenanceItemId,
    required this.title,
    this.url,
    this.shopName,
    this.partNumber,
    this.price,
    this.note,
    required this.isPreferred,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    if (!nullToAbsent || maintenanceItemId != null) {
      map['maintenance_item_id'] = Variable<String>(maintenanceItemId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || shopName != null) {
      map['shop_name'] = Variable<String>(shopName);
    }
    if (!nullToAbsent || partNumber != null) {
      map['part_number'] = Variable<String>(partNumber);
    }
    if (!nullToAbsent || price != null) {
      map['price'] = Variable<int>(price);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['is_preferred'] = Variable<bool>(isPreferred);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  PartPresetsCompanion toCompanion(bool nullToAbsent) {
    return PartPresetsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      maintenanceItemId: maintenanceItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(maintenanceItemId),
      title: Value(title),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      shopName: shopName == null && nullToAbsent
          ? const Value.absent()
          : Value(shopName),
      partNumber: partNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(partNumber),
      price: price == null && nullToAbsent
          ? const Value.absent()
          : Value(price),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      isPreferred: Value(isPreferred),
      sortOrder: Value(sortOrder),
    );
  }

  factory PartPreset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartPreset(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      maintenanceItemId: serializer.fromJson<String?>(
        json['maintenanceItemId'],
      ),
      title: serializer.fromJson<String>(json['title']),
      url: serializer.fromJson<String?>(json['url']),
      shopName: serializer.fromJson<String?>(json['shopName']),
      partNumber: serializer.fromJson<String?>(json['partNumber']),
      price: serializer.fromJson<int?>(json['price']),
      note: serializer.fromJson<String?>(json['note']),
      isPreferred: serializer.fromJson<bool>(json['isPreferred']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'maintenanceItemId': serializer.toJson<String?>(maintenanceItemId),
      'title': serializer.toJson<String>(title),
      'url': serializer.toJson<String?>(url),
      'shopName': serializer.toJson<String?>(shopName),
      'partNumber': serializer.toJson<String?>(partNumber),
      'price': serializer.toJson<int?>(price),
      'note': serializer.toJson<String?>(note),
      'isPreferred': serializer.toJson<bool>(isPreferred),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  PartPreset copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    Value<String?> maintenanceItemId = const Value.absent(),
    String? title,
    Value<String?> url = const Value.absent(),
    Value<String?> shopName = const Value.absent(),
    Value<String?> partNumber = const Value.absent(),
    Value<int?> price = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? isPreferred,
    int? sortOrder,
  }) => PartPreset(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    maintenanceItemId: maintenanceItemId.present
        ? maintenanceItemId.value
        : this.maintenanceItemId,
    title: title ?? this.title,
    url: url.present ? url.value : this.url,
    shopName: shopName.present ? shopName.value : this.shopName,
    partNumber: partNumber.present ? partNumber.value : this.partNumber,
    price: price.present ? price.value : this.price,
    note: note.present ? note.value : this.note,
    isPreferred: isPreferred ?? this.isPreferred,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  PartPreset copyWithCompanion(PartPresetsCompanion data) {
    return PartPreset(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      maintenanceItemId: data.maintenanceItemId.present
          ? data.maintenanceItemId.value
          : this.maintenanceItemId,
      title: data.title.present ? data.title.value : this.title,
      url: data.url.present ? data.url.value : this.url,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      partNumber: data.partNumber.present
          ? data.partNumber.value
          : this.partNumber,
      price: data.price.present ? data.price.value : this.price,
      note: data.note.present ? data.note.value : this.note,
      isPreferred: data.isPreferred.present
          ? data.isPreferred.value
          : this.isPreferred,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartPreset(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('maintenanceItemId: $maintenanceItemId, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('shopName: $shopName, ')
          ..write('partNumber: $partNumber, ')
          ..write('price: $price, ')
          ..write('note: $note, ')
          ..write('isPreferred: $isPreferred, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    maintenanceItemId,
    title,
    url,
    shopName,
    partNumber,
    price,
    note,
    isPreferred,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartPreset &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.maintenanceItemId == this.maintenanceItemId &&
          other.title == this.title &&
          other.url == this.url &&
          other.shopName == this.shopName &&
          other.partNumber == this.partNumber &&
          other.price == this.price &&
          other.note == this.note &&
          other.isPreferred == this.isPreferred &&
          other.sortOrder == this.sortOrder);
}

class PartPresetsCompanion extends UpdateCompanion<PartPreset> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<String?> maintenanceItemId;
  final Value<String> title;
  final Value<String?> url;
  final Value<String?> shopName;
  final Value<String?> partNumber;
  final Value<int?> price;
  final Value<String?> note;
  final Value<bool> isPreferred;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const PartPresetsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.maintenanceItemId = const Value.absent(),
    this.title = const Value.absent(),
    this.url = const Value.absent(),
    this.shopName = const Value.absent(),
    this.partNumber = const Value.absent(),
    this.price = const Value.absent(),
    this.note = const Value.absent(),
    this.isPreferred = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartPresetsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    this.maintenanceItemId = const Value.absent(),
    required String title,
    this.url = const Value.absent(),
    this.shopName = const Value.absent(),
    this.partNumber = const Value.absent(),
    this.price = const Value.absent(),
    this.note = const Value.absent(),
    this.isPreferred = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       title = Value(title);
  static Insertable<PartPreset> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<String>? maintenanceItemId,
    Expression<String>? title,
    Expression<String>? url,
    Expression<String>? shopName,
    Expression<String>? partNumber,
    Expression<int>? price,
    Expression<String>? note,
    Expression<bool>? isPreferred,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (maintenanceItemId != null) 'maintenance_item_id': maintenanceItemId,
      if (title != null) 'title': title,
      if (url != null) 'url': url,
      if (shopName != null) 'shop_name': shopName,
      if (partNumber != null) 'part_number': partNumber,
      if (price != null) 'price': price,
      if (note != null) 'note': note,
      if (isPreferred != null) 'is_preferred': isPreferred,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartPresetsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<String?>? maintenanceItemId,
    Value<String>? title,
    Value<String?>? url,
    Value<String?>? shopName,
    Value<String?>? partNumber,
    Value<int?>? price,
    Value<String?>? note,
    Value<bool>? isPreferred,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return PartPresetsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      maintenanceItemId: maintenanceItemId ?? this.maintenanceItemId,
      title: title ?? this.title,
      url: url ?? this.url,
      shopName: shopName ?? this.shopName,
      partNumber: partNumber ?? this.partNumber,
      price: price ?? this.price,
      note: note ?? this.note,
      isPreferred: isPreferred ?? this.isPreferred,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (maintenanceItemId.present) {
      map['maintenance_item_id'] = Variable<String>(maintenanceItemId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (partNumber.present) {
      map['part_number'] = Variable<String>(partNumber.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isPreferred.present) {
      map['is_preferred'] = Variable<bool>(isPreferred.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartPresetsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('maintenanceItemId: $maintenanceItemId, ')
          ..write('title: $title, ')
          ..write('url: $url, ')
          ..write('shopName: $shopName, ')
          ..write('partNumber: $partNumber, ')
          ..write('price: $price, ')
          ..write('note: $note, ')
          ..write('isPreferred: $isPreferred, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LegalEventsTable extends LegalEvents
    with TableInfo<$LegalEventsTable, LegalEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LegalEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LegalEventType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LegalEventType>($LegalEventsTable.$convertertype);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastDoneDateMeta = const VerificationMeta(
    'lastDoneDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastDoneDate = GeneratedColumn<DateTime>(
    'last_done_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurrenceMonthsMeta = const VerificationMeta(
    'recurrenceMonths',
  );
  @override
  late final GeneratedColumn<int> recurrenceMonths = GeneratedColumn<int>(
    'recurrence_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCostMeta = const VerificationMeta(
    'lastCost',
  );
  @override
  late final GeneratedColumn<int> lastCost = GeneratedColumn<int>(
    'last_cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    type,
    title,
    dueDate,
    lastDoneDate,
    recurrenceMonths,
    lastCost,
    isEnabled,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'legal_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LegalEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('last_done_date')) {
      context.handle(
        _lastDoneDateMeta,
        lastDoneDate.isAcceptableOrUnknown(
          data['last_done_date']!,
          _lastDoneDateMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_months')) {
      context.handle(
        _recurrenceMonthsMeta,
        recurrenceMonths.isAcceptableOrUnknown(
          data['recurrence_months']!,
          _recurrenceMonthsMeta,
        ),
      );
    }
    if (data.containsKey('last_cost')) {
      context.handle(
        _lastCostMeta,
        lastCost.isAcceptableOrUnknown(data['last_cost']!, _lastCostMeta),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LegalEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LegalEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      type: $LegalEventsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      lastDoneDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_done_date'],
      ),
      recurrenceMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_months'],
      ),
      lastCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_cost'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $LegalEventsTable createAlias(String alias) {
    return $LegalEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LegalEventType, String, String> $convertertype =
      const EnumNameConverter<LegalEventType>(LegalEventType.values);
}

class LegalEvent extends DataClass implements Insertable<LegalEvent> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final LegalEventType type;

  /// `type == custom` のときの名称。
  final String? title;

  /// 次回の満了日・期限。
  final DateTime? dueDate;
  final DateTime? lastDoneDate;

  /// 更新周期（月）。完了時の次回日算出に使う。
  final int? recurrenceMonths;
  final int? lastCost;
  final bool isEnabled;

  /// 保険会社名、証券番号など。
  final String? note;
  const LegalEvent({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.type,
    this.title,
    this.dueDate,
    this.lastDoneDate,
    this.recurrenceMonths,
    this.lastCost,
    required this.isEnabled,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    {
      map['type'] = Variable<String>(
        $LegalEventsTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || lastDoneDate != null) {
      map['last_done_date'] = Variable<DateTime>(lastDoneDate);
    }
    if (!nullToAbsent || recurrenceMonths != null) {
      map['recurrence_months'] = Variable<int>(recurrenceMonths);
    }
    if (!nullToAbsent || lastCost != null) {
      map['last_cost'] = Variable<int>(lastCost);
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  LegalEventsCompanion toCompanion(bool nullToAbsent) {
    return LegalEventsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      type: Value(type),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      lastDoneDate: lastDoneDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastDoneDate),
      recurrenceMonths: recurrenceMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceMonths),
      lastCost: lastCost == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCost),
      isEnabled: Value(isEnabled),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory LegalEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LegalEvent(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      type: $LegalEventsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      title: serializer.fromJson<String?>(json['title']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      lastDoneDate: serializer.fromJson<DateTime?>(json['lastDoneDate']),
      recurrenceMonths: serializer.fromJson<int?>(json['recurrenceMonths']),
      lastCost: serializer.fromJson<int?>(json['lastCost']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'type': serializer.toJson<String>(
        $LegalEventsTable.$convertertype.toJson(type),
      ),
      'title': serializer.toJson<String?>(title),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'lastDoneDate': serializer.toJson<DateTime?>(lastDoneDate),
      'recurrenceMonths': serializer.toJson<int?>(recurrenceMonths),
      'lastCost': serializer.toJson<int?>(lastCost),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'note': serializer.toJson<String?>(note),
    };
  }

  LegalEvent copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    LegalEventType? type,
    Value<String?> title = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    Value<DateTime?> lastDoneDate = const Value.absent(),
    Value<int?> recurrenceMonths = const Value.absent(),
    Value<int?> lastCost = const Value.absent(),
    bool? isEnabled,
    Value<String?> note = const Value.absent(),
  }) => LegalEvent(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    type: type ?? this.type,
    title: title.present ? title.value : this.title,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    lastDoneDate: lastDoneDate.present ? lastDoneDate.value : this.lastDoneDate,
    recurrenceMonths: recurrenceMonths.present
        ? recurrenceMonths.value
        : this.recurrenceMonths,
    lastCost: lastCost.present ? lastCost.value : this.lastCost,
    isEnabled: isEnabled ?? this.isEnabled,
    note: note.present ? note.value : this.note,
  );
  LegalEvent copyWithCompanion(LegalEventsCompanion data) {
    return LegalEvent(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      lastDoneDate: data.lastDoneDate.present
          ? data.lastDoneDate.value
          : this.lastDoneDate,
      recurrenceMonths: data.recurrenceMonths.present
          ? data.recurrenceMonths.value
          : this.recurrenceMonths,
      lastCost: data.lastCost.present ? data.lastCost.value : this.lastCost,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LegalEvent(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('dueDate: $dueDate, ')
          ..write('lastDoneDate: $lastDoneDate, ')
          ..write('recurrenceMonths: $recurrenceMonths, ')
          ..write('lastCost: $lastCost, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    type,
    title,
    dueDate,
    lastDoneDate,
    recurrenceMonths,
    lastCost,
    isEnabled,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LegalEvent &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.type == this.type &&
          other.title == this.title &&
          other.dueDate == this.dueDate &&
          other.lastDoneDate == this.lastDoneDate &&
          other.recurrenceMonths == this.recurrenceMonths &&
          other.lastCost == this.lastCost &&
          other.isEnabled == this.isEnabled &&
          other.note == this.note);
}

class LegalEventsCompanion extends UpdateCompanion<LegalEvent> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<LegalEventType> type;
  final Value<String?> title;
  final Value<DateTime?> dueDate;
  final Value<DateTime?> lastDoneDate;
  final Value<int?> recurrenceMonths;
  final Value<int?> lastCost;
  final Value<bool> isEnabled;
  final Value<String?> note;
  final Value<int> rowid;
  const LegalEventsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.lastDoneDate = const Value.absent(),
    this.recurrenceMonths = const Value.absent(),
    this.lastCost = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LegalEventsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required LegalEventType type,
    this.title = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.lastDoneDate = const Value.absent(),
    this.recurrenceMonths = const Value.absent(),
    this.lastCost = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       type = Value(type);
  static Insertable<LegalEvent> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<String>? type,
    Expression<String>? title,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? lastDoneDate,
    Expression<int>? recurrenceMonths,
    Expression<int>? lastCost,
    Expression<bool>? isEnabled,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (dueDate != null) 'due_date': dueDate,
      if (lastDoneDate != null) 'last_done_date': lastDoneDate,
      if (recurrenceMonths != null) 'recurrence_months': recurrenceMonths,
      if (lastCost != null) 'last_cost': lastCost,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LegalEventsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<LegalEventType>? type,
    Value<String?>? title,
    Value<DateTime?>? dueDate,
    Value<DateTime?>? lastDoneDate,
    Value<int?>? recurrenceMonths,
    Value<int?>? lastCost,
    Value<bool>? isEnabled,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return LegalEventsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      type: type ?? this.type,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      lastDoneDate: lastDoneDate ?? this.lastDoneDate,
      recurrenceMonths: recurrenceMonths ?? this.recurrenceMonths,
      lastCost: lastCost ?? this.lastCost,
      isEnabled: isEnabled ?? this.isEnabled,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $LegalEventsTable.$convertertype.toSql(type.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (lastDoneDate.present) {
      map['last_done_date'] = Variable<DateTime>(lastDoneDate.value);
    }
    if (recurrenceMonths.present) {
      map['recurrence_months'] = Variable<int>(recurrenceMonths.value);
    }
    if (lastCost.present) {
      map['last_cost'] = Variable<int>(lastCost.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LegalEventsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('dueDate: $dueDate, ')
          ..write('lastDoneDate: $lastDoneDate, ')
          ..write('recurrenceMonths: $recurrenceMonths, ')
          ..write('lastCost: $lastCost, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ExpenseCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ExpenseCategory>($ExpensesTable.$convertercategory);
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    category,
    spentAt,
    amount,
    title,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Expense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      category: $ExpensesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ExpenseCategory, String, String>
  $convertercategory = const EnumNameConverter<ExpenseCategory>(
    ExpenseCategory.values,
  );
}

class Expense extends DataClass implements Insertable<Expense> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final ExpenseCategory category;
  final DateTime spentAt;
  final int amount;
  final String title;
  final String? note;
  const Expense({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.category,
    required this.spentAt,
    required this.amount,
    required this.title,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    {
      map['category'] = Variable<String>(
        $ExpensesTable.$convertercategory.toSql(category),
      );
    }
    map['spent_at'] = Variable<DateTime>(spentAt);
    map['amount'] = Variable<int>(amount);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      category: Value(category),
      spentAt: Value(spentAt),
      amount: Value(amount),
      title: Value(title),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Expense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      category: $ExpensesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      amount: serializer.fromJson<int>(json['amount']),
      title: serializer.fromJson<String>(json['title']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'category': serializer.toJson<String>(
        $ExpensesTable.$convertercategory.toJson(category),
      ),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'amount': serializer.toJson<int>(amount),
      'title': serializer.toJson<String>(title),
      'note': serializer.toJson<String?>(note),
    };
  }

  Expense copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    ExpenseCategory? category,
    DateTime? spentAt,
    int? amount,
    String? title,
    Value<String?> note = const Value.absent(),
  }) => Expense(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    category: category ?? this.category,
    spentAt: spentAt ?? this.spentAt,
    amount: amount ?? this.amount,
    title: title ?? this.title,
    note: note.present ? note.value : this.note,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      category: data.category.present ? data.category.value : this.category,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      amount: data.amount.present ? data.amount.value : this.amount,
      title: data.title.present ? data.title.value : this.title,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('category: $category, ')
          ..write('spentAt: $spentAt, ')
          ..write('amount: $amount, ')
          ..write('title: $title, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    category,
    spentAt,
    amount,
    title,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.category == this.category &&
          other.spentAt == this.spentAt &&
          other.amount == this.amount &&
          other.title == this.title &&
          other.note == this.note);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<ExpenseCategory> category;
  final Value<DateTime> spentAt;
  final Value<int> amount;
  final Value<String> title;
  final Value<String?> note;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.category = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.amount = const Value.absent(),
    this.title = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required ExpenseCategory category,
    required DateTime spentAt,
    required int amount,
    required String title,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       category = Value(category),
       spentAt = Value(spentAt),
       amount = Value(amount),
       title = Value(title);
  static Insertable<Expense> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<String>? category,
    Expression<DateTime>? spentAt,
    Expression<int>? amount,
    Expression<String>? title,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (category != null) 'category': category,
      if (spentAt != null) 'spent_at': spentAt,
      if (amount != null) 'amount': amount,
      if (title != null) 'title': title,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<ExpenseCategory>? category,
    Value<DateTime>? spentAt,
    Value<int>? amount,
    Value<String>? title,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      category: category ?? this.category,
      spentAt: spentAt ?? this.spentAt,
      amount: amount ?? this.amount,
      title: title ?? this.title,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $ExpensesTable.$convertercategory.toSql(category.value),
      );
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('category: $category, ')
          ..write('spentAt: $spentAt, ')
          ..write('amount: $amount, ')
          ..write('title: $title, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObdReadingsTable extends ObdReadings
    with TableInfo<$ObdReadingsTable, ObdReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObdReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pidMeta = const VerificationMeta('pid');
  @override
  late final GeneratedColumn<String> pid = GeneratedColumn<String>(
    'pid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pidLabelMeta = const VerificationMeta(
    'pidLabel',
  );
  @override
  late final GeneratedColumn<String> pidLabel = GeneratedColumn<String>(
    'pid_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    recordedAt,
    pid,
    pidLabel,
    value,
    unit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'obd_readings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObdReading> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('pid')) {
      context.handle(
        _pidMeta,
        pid.isAcceptableOrUnknown(data['pid']!, _pidMeta),
      );
    } else if (isInserting) {
      context.missing(_pidMeta);
    }
    if (data.containsKey('pid_label')) {
      context.handle(
        _pidLabelMeta,
        pidLabel.isAcceptableOrUnknown(data['pid_label']!, _pidLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_pidLabelMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObdReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObdReading(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      pid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pid'],
      )!,
      pidLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pid_label'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
    );
  }

  @override
  $ObdReadingsTable createAlias(String alias) {
    return $ObdReadingsTable(attachedDatabase, alias);
  }
}

class ObdReading extends DataClass implements Insertable<ObdReading> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;
  final DateTime recordedAt;

  /// OBD2 の PID（例: `010C`）。車種ごとの対応可否を後から追う手がかり。
  final String pid;

  /// 表示名（例: `エンジン回転数`）。CSV に出したときに読めるよう文字列で持つ。
  final String pidLabel;
  final double value;
  final String unit;
  const ObdReading({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.recordedAt,
    required this.pid,
    required this.pidLabel,
    required this.value,
    required this.unit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['pid'] = Variable<String>(pid);
    map['pid_label'] = Variable<String>(pidLabel);
    map['value'] = Variable<double>(value);
    map['unit'] = Variable<String>(unit);
    return map;
  }

  ObdReadingsCompanion toCompanion(bool nullToAbsent) {
    return ObdReadingsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      recordedAt: Value(recordedAt),
      pid: Value(pid),
      pidLabel: Value(pidLabel),
      value: Value(value),
      unit: Value(unit),
    );
  }

  factory ObdReading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObdReading(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      pid: serializer.fromJson<String>(json['pid']),
      pidLabel: serializer.fromJson<String>(json['pidLabel']),
      value: serializer.fromJson<double>(json['value']),
      unit: serializer.fromJson<String>(json['unit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'pid': serializer.toJson<String>(pid),
      'pidLabel': serializer.toJson<String>(pidLabel),
      'value': serializer.toJson<double>(value),
      'unit': serializer.toJson<String>(unit),
    };
  }

  ObdReading copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    DateTime? recordedAt,
    String? pid,
    String? pidLabel,
    double? value,
    String? unit,
  }) => ObdReading(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    recordedAt: recordedAt ?? this.recordedAt,
    pid: pid ?? this.pid,
    pidLabel: pidLabel ?? this.pidLabel,
    value: value ?? this.value,
    unit: unit ?? this.unit,
  );
  ObdReading copyWithCompanion(ObdReadingsCompanion data) {
    return ObdReading(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      pid: data.pid.present ? data.pid.value : this.pid,
      pidLabel: data.pidLabel.present ? data.pidLabel.value : this.pidLabel,
      value: data.value.present ? data.value.value : this.value,
      unit: data.unit.present ? data.unit.value : this.unit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObdReading(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('pid: $pid, ')
          ..write('pidLabel: $pidLabel, ')
          ..write('value: $value, ')
          ..write('unit: $unit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    recordedAt,
    pid,
    pidLabel,
    value,
    unit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObdReading &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.recordedAt == this.recordedAt &&
          other.pid == this.pid &&
          other.pidLabel == this.pidLabel &&
          other.value == this.value &&
          other.unit == this.unit);
}

class ObdReadingsCompanion extends UpdateCompanion<ObdReading> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<DateTime> recordedAt;
  final Value<String> pid;
  final Value<String> pidLabel;
  final Value<double> value;
  final Value<String> unit;
  final Value<int> rowid;
  const ObdReadingsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.pid = const Value.absent(),
    this.pidLabel = const Value.absent(),
    this.value = const Value.absent(),
    this.unit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObdReadingsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required DateTime recordedAt,
    required String pid,
    required String pidLabel,
    required double value,
    required String unit,
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       recordedAt = Value(recordedAt),
       pid = Value(pid),
       pidLabel = Value(pidLabel),
       value = Value(value),
       unit = Value(unit);
  static Insertable<ObdReading> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<DateTime>? recordedAt,
    Expression<String>? pid,
    Expression<String>? pidLabel,
    Expression<double>? value,
    Expression<String>? unit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (pid != null) 'pid': pid,
      if (pidLabel != null) 'pid_label': pidLabel,
      if (value != null) 'value': value,
      if (unit != null) 'unit': unit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObdReadingsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<DateTime>? recordedAt,
    Value<String>? pid,
    Value<String>? pidLabel,
    Value<double>? value,
    Value<String>? unit,
    Value<int>? rowid,
  }) {
    return ObdReadingsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      recordedAt: recordedAt ?? this.recordedAt,
      pid: pid ?? this.pid,
      pidLabel: pidLabel ?? this.pidLabel,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (pid.present) {
      map['pid'] = Variable<String>(pid.value);
    }
    if (pidLabel.present) {
      map['pid_label'] = Variable<String>(pidLabel.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObdReadingsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('pid: $pid, ')
          ..write('pidLabel: $pidLabel, ')
          ..write('value: $value, ')
          ..write('unit: $unit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObdTroubleCodesTable extends ObdTroubleCodes
    with TableInfo<$ObdTroubleCodesTable, ObdTroubleCode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObdTroubleCodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: appUuid.v4,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detectedAt = GeneratedColumn<DateTime>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clearedAtMeta = const VerificationMeta(
    'clearedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clearedAt = GeneratedColumn<DateTime>(
    'cleared_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    code,
    description,
    detectedAt,
    clearedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'obd_trouble_codes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObdTroubleCode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('cleared_at')) {
      context.handle(
        _clearedAtMeta,
        clearedAt.isAcceptableOrUnknown(data['cleared_at']!, _clearedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObdTroubleCode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObdTroubleCode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detected_at'],
      )!,
      clearedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cleared_at'],
      ),
    );
  }

  @override
  $ObdTroubleCodesTable createAlias(String alias) {
    return $ObdTroubleCodesTable(attachedDatabase, alias);
  }
}

class ObdTroubleCode extends DataClass implements Insertable<ObdTroubleCode> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String vehicleId;

  /// 例: `P0301`。
  final String code;

  /// 日本語の説明。辞書に無いコードは null（コードだけ表示する）。
  final String? description;
  final DateTime detectedAt;

  /// アプリから消去した日時。車側で自然に消えた場合は null のまま。
  final DateTime? clearedAt;
  const ObdTroubleCode({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.vehicleId,
    required this.code,
    this.description,
    required this.detectedAt,
    this.clearedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['detected_at'] = Variable<DateTime>(detectedAt);
    if (!nullToAbsent || clearedAt != null) {
      map['cleared_at'] = Variable<DateTime>(clearedAt);
    }
    return map;
  }

  ObdTroubleCodesCompanion toCompanion(bool nullToAbsent) {
    return ObdTroubleCodesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      vehicleId: Value(vehicleId),
      code: Value(code),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      detectedAt: Value(detectedAt),
      clearedAt: clearedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(clearedAt),
    );
  }

  factory ObdTroubleCode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObdTroubleCode(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      code: serializer.fromJson<String>(json['code']),
      description: serializer.fromJson<String?>(json['description']),
      detectedAt: serializer.fromJson<DateTime>(json['detectedAt']),
      clearedAt: serializer.fromJson<DateTime?>(json['clearedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'code': serializer.toJson<String>(code),
      'description': serializer.toJson<String?>(description),
      'detectedAt': serializer.toJson<DateTime>(detectedAt),
      'clearedAt': serializer.toJson<DateTime?>(clearedAt),
    };
  }

  ObdTroubleCode copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? vehicleId,
    String? code,
    Value<String?> description = const Value.absent(),
    DateTime? detectedAt,
    Value<DateTime?> clearedAt = const Value.absent(),
  }) => ObdTroubleCode(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    vehicleId: vehicleId ?? this.vehicleId,
    code: code ?? this.code,
    description: description.present ? description.value : this.description,
    detectedAt: detectedAt ?? this.detectedAt,
    clearedAt: clearedAt.present ? clearedAt.value : this.clearedAt,
  );
  ObdTroubleCode copyWithCompanion(ObdTroubleCodesCompanion data) {
    return ObdTroubleCode(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      code: data.code.present ? data.code.value : this.code,
      description: data.description.present
          ? data.description.value
          : this.description,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      clearedAt: data.clearedAt.present ? data.clearedAt.value : this.clearedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObdTroubleCode(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('code: $code, ')
          ..write('description: $description, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('clearedAt: $clearedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    vehicleId,
    code,
    description,
    detectedAt,
    clearedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObdTroubleCode &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.vehicleId == this.vehicleId &&
          other.code == this.code &&
          other.description == this.description &&
          other.detectedAt == this.detectedAt &&
          other.clearedAt == this.clearedAt);
}

class ObdTroubleCodesCompanion extends UpdateCompanion<ObdTroubleCode> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> vehicleId;
  final Value<String> code;
  final Value<String?> description;
  final Value<DateTime> detectedAt;
  final Value<DateTime?> clearedAt;
  final Value<int> rowid;
  const ObdTroubleCodesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.code = const Value.absent(),
    this.description = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.clearedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObdTroubleCodesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String vehicleId,
    required String code,
    this.description = const Value.absent(),
    required DateTime detectedAt,
    this.clearedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       code = Value(code),
       detectedAt = Value(detectedAt);
  static Insertable<ObdTroubleCode> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? vehicleId,
    Expression<String>? code,
    Expression<String>? description,
    Expression<DateTime>? detectedAt,
    Expression<DateTime>? clearedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (code != null) 'code': code,
      if (description != null) 'description': description,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (clearedAt != null) 'cleared_at': clearedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObdTroubleCodesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? vehicleId,
    Value<String>? code,
    Value<String?>? description,
    Value<DateTime>? detectedAt,
    Value<DateTime?>? clearedAt,
    Value<int>? rowid,
  }) {
    return ObdTroubleCodesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      vehicleId: vehicleId ?? this.vehicleId,
      code: code ?? this.code,
      description: description ?? this.description,
      detectedAt: detectedAt ?? this.detectedAt,
      clearedAt: clearedAt ?? this.clearedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<DateTime>(detectedAt.value);
    }
    if (clearedAt.present) {
      map['cleared_at'] = Variable<DateTime>(clearedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObdTroubleCodesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('code: $code, ')
          ..write('description: $description, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('clearedAt: $clearedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $VehiclePartSpecsTable vehiclePartSpecs = $VehiclePartSpecsTable(
    this,
  );
  late final $OdometerReadingsTable odometerReadings = $OdometerReadingsTable(
    this,
  );
  late final $FuelRecordsTable fuelRecords = $FuelRecordsTable(this);
  late final $MaintenanceItemsTable maintenanceItems = $MaintenanceItemsTable(
    this,
  );
  late final $MaintenanceRecordsTable maintenanceRecords =
      $MaintenanceRecordsTable(this);
  late final $PartPresetsTable partPresets = $PartPresetsTable(this);
  late final $LegalEventsTable legalEvents = $LegalEventsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $ObdReadingsTable obdReadings = $ObdReadingsTable(this);
  late final $ObdTroubleCodesTable obdTroubleCodes = $ObdTroubleCodesTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final VehicleDao vehicleDao = VehicleDao(this as AppDatabase);
  late final OdometerDao odometerDao = OdometerDao(this as AppDatabase);
  late final FuelDao fuelDao = FuelDao(this as AppDatabase);
  late final MaintenanceDao maintenanceDao = MaintenanceDao(
    this as AppDatabase,
  );
  late final PartPresetDao partPresetDao = PartPresetDao(this as AppDatabase);
  late final LegalEventDao legalEventDao = LegalEventDao(this as AppDatabase);
  late final ExpenseDao expenseDao = ExpenseDao(this as AppDatabase);
  late final ObdDao obdDao = ObdDao(this as AppDatabase);
  late final SettingsDao settingsDao = SettingsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    vehiclePartSpecs,
    odometerReadings,
    fuelRecords,
    maintenanceItems,
    maintenanceRecords,
    partPresets,
    legalEvents,
    expenses,
    obdReadings,
    obdTroubleCodes,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('vehicle_part_specs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('odometer_readings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fuel_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'maintenance_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_records', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('part_presets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'maintenance_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('part_presets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('legal_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expenses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('obd_readings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('obd_trouble_codes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$VehiclesTableCreateCompanionBuilder =
    VehiclesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String name,
      required VehicleKind kind,
      Value<String?> maker,
      Value<String?> model,
      Value<String?> grade,
      Value<String?> modelCode,
      Value<String?> catalogMakerId,
      Value<String?> generationCode,
      Value<String?> generationPhase,
      Value<int?> modelYear,
      Value<DateTime?> firstRegistrationDate,
      Value<int?> displacementCc,
      Value<bool> isCargo,
      Value<String?> plateRegion,
      Value<String?> plateClass,
      Value<String?> plateKana,
      Value<String?> plateNumber,
      Value<String?> color,
      Value<FuelType> fuelType,
      Value<double?> tankCapacityL,
      Value<DateTime?> purchaseDate,
      Value<double?> purchaseOdometerKm,
      Value<int?> purchasePrice,
      Value<double> currentOdometerKm,
      Value<String?> photoPath,
      Value<bool> isArchived,
      Value<bool> isSevereCondition,
      Value<int> sortOrder,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$VehiclesTableUpdateCompanionBuilder =
    VehiclesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> name,
      Value<VehicleKind> kind,
      Value<String?> maker,
      Value<String?> model,
      Value<String?> grade,
      Value<String?> modelCode,
      Value<String?> catalogMakerId,
      Value<String?> generationCode,
      Value<String?> generationPhase,
      Value<int?> modelYear,
      Value<DateTime?> firstRegistrationDate,
      Value<int?> displacementCc,
      Value<bool> isCargo,
      Value<String?> plateRegion,
      Value<String?> plateClass,
      Value<String?> plateKana,
      Value<String?> plateNumber,
      Value<String?> color,
      Value<FuelType> fuelType,
      Value<double?> tankCapacityL,
      Value<DateTime?> purchaseDate,
      Value<double?> purchaseOdometerKm,
      Value<int?> purchasePrice,
      Value<double> currentOdometerKm,
      Value<String?> photoPath,
      Value<bool> isArchived,
      Value<bool> isSevereCondition,
      Value<int> sortOrder,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$VehiclesTableReferences
    extends BaseReferences<_$AppDatabase, $VehiclesTable, Vehicle> {
  $$VehiclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VehiclePartSpecsTable, List<VehiclePartSpec>>
  _vehiclePartSpecsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.vehiclePartSpecs,
    aliasName: 'vehicles__id__vehicle_part_specs__vehicle_id',
  );

  $$VehiclePartSpecsTableProcessedTableManager get vehiclePartSpecsRefs {
    final manager = $$VehiclePartSpecsTableTableManager(
      $_db,
      $_db.vehiclePartSpecs,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _vehiclePartSpecsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OdometerReadingsTable, List<OdometerReading>>
  _odometerReadingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.odometerReadings,
    aliasName: 'vehicles__id__odometer_readings__vehicle_id',
  );

  $$OdometerReadingsTableProcessedTableManager get odometerReadingsRefs {
    final manager = $$OdometerReadingsTableTableManager(
      $_db,
      $_db.odometerReadings,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _odometerReadingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FuelRecordsTable, List<FuelRecord>>
  _fuelRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fuelRecords,
    aliasName: 'vehicles__id__fuel_records__vehicle_id',
  );

  $$FuelRecordsTableProcessedTableManager get fuelRecordsRefs {
    final manager = $$FuelRecordsTableTableManager(
      $_db,
      $_db.fuelRecords,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fuelRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MaintenanceItemsTable, List<MaintenanceItem>>
  _maintenanceItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.maintenanceItems,
    aliasName: 'vehicles__id__maintenance_items__vehicle_id',
  );

  $$MaintenanceItemsTableProcessedTableManager get maintenanceItemsRefs {
    final manager = $$MaintenanceItemsTableTableManager(
      $_db,
      $_db.maintenanceItems,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MaintenanceRecordsTable, List<MaintenanceRecord>>
  _maintenanceRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.maintenanceRecords,
        aliasName: 'vehicles__id__maintenance_records__vehicle_id',
      );

  $$MaintenanceRecordsTableProcessedTableManager get maintenanceRecordsRefs {
    final manager = $$MaintenanceRecordsTableTableManager(
      $_db,
      $_db.maintenanceRecords,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PartPresetsTable, List<PartPreset>>
  _partPresetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.partPresets,
    aliasName: 'vehicles__id__part_presets__vehicle_id',
  );

  $$PartPresetsTableProcessedTableManager get partPresetsRefs {
    final manager = $$PartPresetsTableTableManager(
      $_db,
      $_db.partPresets,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partPresetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LegalEventsTable, List<LegalEvent>>
  _legalEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.legalEvents,
    aliasName: 'vehicles__id__legal_events__vehicle_id',
  );

  $$LegalEventsTableProcessedTableManager get legalEventsRefs {
    final manager = $$LegalEventsTableTableManager(
      $_db,
      $_db.legalEvents,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_legalEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'vehicles__id__expenses__vehicle_id',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObdReadingsTable, List<ObdReading>>
  _obdReadingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.obdReadings,
    aliasName: 'vehicles__id__obd_readings__vehicle_id',
  );

  $$ObdReadingsTableProcessedTableManager get obdReadingsRefs {
    final manager = $$ObdReadingsTableTableManager(
      $_db,
      $_db.obdReadings,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_obdReadingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObdTroubleCodesTable, List<ObdTroubleCode>>
  _obdTroubleCodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.obdTroubleCodes,
    aliasName: 'vehicles__id__obd_trouble_codes__vehicle_id',
  );

  $$ObdTroubleCodesTableProcessedTableManager get obdTroubleCodesRefs {
    final manager = $$ObdTroubleCodesTableTableManager(
      $_db,
      $_db.obdTroubleCodes,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _obdTroubleCodesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VehiclesTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<VehicleKind, VehicleKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get maker => $composableBuilder(
    column: $table.maker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelCode => $composableBuilder(
    column: $table.modelCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogMakerId => $composableBuilder(
    column: $table.catalogMakerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get generationCode => $composableBuilder(
    column: $table.generationCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get generationPhase => $composableBuilder(
    column: $table.generationPhase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modelYear => $composableBuilder(
    column: $table.modelYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstRegistrationDate => $composableBuilder(
    column: $table.firstRegistrationDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displacementCc => $composableBuilder(
    column: $table.displacementCc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCargo => $composableBuilder(
    column: $table.isCargo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateRegion => $composableBuilder(
    column: $table.plateRegion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateClass => $composableBuilder(
    column: $table.plateClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateKana => $composableBuilder(
    column: $table.plateKana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FuelType, FuelType, String> get fuelType =>
      $composableBuilder(
        column: $table.fuelType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get tankCapacityL => $composableBuilder(
    column: $table.tankCapacityL,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get purchaseOdometerKm => $composableBuilder(
    column: $table.purchaseOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentOdometerKm => $composableBuilder(
    column: $table.currentOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSevereCondition => $composableBuilder(
    column: $table.isSevereCondition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> vehiclePartSpecsRefs(
    Expression<bool> Function($$VehiclePartSpecsTableFilterComposer f) f,
  ) {
    final $$VehiclePartSpecsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehiclePartSpecs,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclePartSpecsTableFilterComposer(
            $db: $db,
            $table: $db.vehiclePartSpecs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> odometerReadingsRefs(
    Expression<bool> Function($$OdometerReadingsTableFilterComposer f) f,
  ) {
    final $$OdometerReadingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.odometerReadings,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OdometerReadingsTableFilterComposer(
            $db: $db,
            $table: $db.odometerReadings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fuelRecordsRefs(
    Expression<bool> Function($$FuelRecordsTableFilterComposer f) f,
  ) {
    final $$FuelRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelRecords,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelRecordsTableFilterComposer(
            $db: $db,
            $table: $db.fuelRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenanceItemsRefs(
    Expression<bool> Function($$MaintenanceItemsTableFilterComposer f) f,
  ) {
    final $$MaintenanceItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> maintenanceRecordsRefs(
    Expression<bool> Function($$MaintenanceRecordsTableFilterComposer f) f,
  ) {
    final $$MaintenanceRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceRecords,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceRecordsTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partPresetsRefs(
    Expression<bool> Function($$PartPresetsTableFilterComposer f) f,
  ) {
    final $$PartPresetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partPresets,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartPresetsTableFilterComposer(
            $db: $db,
            $table: $db.partPresets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> legalEventsRefs(
    Expression<bool> Function($$LegalEventsTableFilterComposer f) f,
  ) {
    final $$LegalEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.legalEvents,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LegalEventsTableFilterComposer(
            $db: $db,
            $table: $db.legalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> obdReadingsRefs(
    Expression<bool> Function($$ObdReadingsTableFilterComposer f) f,
  ) {
    final $$ObdReadingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obdReadings,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObdReadingsTableFilterComposer(
            $db: $db,
            $table: $db.obdReadings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> obdTroubleCodesRefs(
    Expression<bool> Function($$ObdTroubleCodesTableFilterComposer f) f,
  ) {
    final $$ObdTroubleCodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obdTroubleCodes,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObdTroubleCodesTableFilterComposer(
            $db: $db,
            $table: $db.obdTroubleCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get maker => $composableBuilder(
    column: $table.maker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelCode => $composableBuilder(
    column: $table.modelCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogMakerId => $composableBuilder(
    column: $table.catalogMakerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get generationCode => $composableBuilder(
    column: $table.generationCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get generationPhase => $composableBuilder(
    column: $table.generationPhase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modelYear => $composableBuilder(
    column: $table.modelYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstRegistrationDate => $composableBuilder(
    column: $table.firstRegistrationDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displacementCc => $composableBuilder(
    column: $table.displacementCc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCargo => $composableBuilder(
    column: $table.isCargo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateRegion => $composableBuilder(
    column: $table.plateRegion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateClass => $composableBuilder(
    column: $table.plateClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateKana => $composableBuilder(
    column: $table.plateKana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tankCapacityL => $composableBuilder(
    column: $table.tankCapacityL,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get purchaseOdometerKm => $composableBuilder(
    column: $table.purchaseOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentOdometerKm => $composableBuilder(
    column: $table.currentOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSevereCondition => $composableBuilder(
    column: $table.isSevereCondition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VehicleKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get maker =>
      $composableBuilder(column: $table.maker, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<String> get modelCode =>
      $composableBuilder(column: $table.modelCode, builder: (column) => column);

  GeneratedColumn<String> get catalogMakerId => $composableBuilder(
    column: $table.catalogMakerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get generationCode => $composableBuilder(
    column: $table.generationCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get generationPhase => $composableBuilder(
    column: $table.generationPhase,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modelYear =>
      $composableBuilder(column: $table.modelYear, builder: (column) => column);

  GeneratedColumn<DateTime> get firstRegistrationDate => $composableBuilder(
    column: $table.firstRegistrationDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get displacementCc => $composableBuilder(
    column: $table.displacementCc,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCargo =>
      $composableBuilder(column: $table.isCargo, builder: (column) => column);

  GeneratedColumn<String> get plateRegion => $composableBuilder(
    column: $table.plateRegion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plateClass => $composableBuilder(
    column: $table.plateClass,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plateKana =>
      $composableBuilder(column: $table.plateKana, builder: (column) => column);

  GeneratedColumn<String> get plateNumber => $composableBuilder(
    column: $table.plateNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FuelType, String> get fuelType =>
      $composableBuilder(column: $table.fuelType, builder: (column) => column);

  GeneratedColumn<double> get tankCapacityL => $composableBuilder(
    column: $table.tankCapacityL,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get purchaseOdometerKm => $composableBuilder(
    column: $table.purchaseOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentOdometerKm => $composableBuilder(
    column: $table.currentOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSevereCondition => $composableBuilder(
    column: $table.isSevereCondition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  Expression<T> vehiclePartSpecsRefs<T extends Object>(
    Expression<T> Function($$VehiclePartSpecsTableAnnotationComposer a) f,
  ) {
    final $$VehiclePartSpecsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vehiclePartSpecs,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclePartSpecsTableAnnotationComposer(
            $db: $db,
            $table: $db.vehiclePartSpecs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> odometerReadingsRefs<T extends Object>(
    Expression<T> Function($$OdometerReadingsTableAnnotationComposer a) f,
  ) {
    final $$OdometerReadingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.odometerReadings,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OdometerReadingsTableAnnotationComposer(
            $db: $db,
            $table: $db.odometerReadings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fuelRecordsRefs<T extends Object>(
    Expression<T> Function($$FuelRecordsTableAnnotationComposer a) f,
  ) {
    final $$FuelRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fuelRecords,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FuelRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.fuelRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenanceItemsRefs<T extends Object>(
    Expression<T> Function($$MaintenanceItemsTableAnnotationComposer a) f,
  ) {
    final $$MaintenanceItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> maintenanceRecordsRefs<T extends Object>(
    Expression<T> Function($$MaintenanceRecordsTableAnnotationComposer a) f,
  ) {
    final $$MaintenanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.maintenanceRecords,
          getReferencedColumn: (t) => t.vehicleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> partPresetsRefs<T extends Object>(
    Expression<T> Function($$PartPresetsTableAnnotationComposer a) f,
  ) {
    final $$PartPresetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partPresets,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartPresetsTableAnnotationComposer(
            $db: $db,
            $table: $db.partPresets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> legalEventsRefs<T extends Object>(
    Expression<T> Function($$LegalEventsTableAnnotationComposer a) f,
  ) {
    final $$LegalEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.legalEvents,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LegalEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.legalEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> obdReadingsRefs<T extends Object>(
    Expression<T> Function($$ObdReadingsTableAnnotationComposer a) f,
  ) {
    final $$ObdReadingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obdReadings,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObdReadingsTableAnnotationComposer(
            $db: $db,
            $table: $db.obdReadings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> obdTroubleCodesRefs<T extends Object>(
    Expression<T> Function($$ObdTroubleCodesTableAnnotationComposer a) f,
  ) {
    final $$ObdTroubleCodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obdTroubleCodes,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObdTroubleCodesTableAnnotationComposer(
            $db: $db,
            $table: $db.obdTroubleCodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclesTable,
          Vehicle,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (Vehicle, $$VehiclesTableReferences),
          Vehicle,
          PrefetchHooks Function({
            bool vehiclePartSpecsRefs,
            bool odometerReadingsRefs,
            bool fuelRecordsRefs,
            bool maintenanceItemsRefs,
            bool maintenanceRecordsRefs,
            bool partPresetsRefs,
            bool legalEventsRefs,
            bool expensesRefs,
            bool obdReadingsRefs,
            bool obdTroubleCodesRefs,
          })
        > {
  $$VehiclesTableTableManager(_$AppDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<VehicleKind> kind = const Value.absent(),
                Value<String?> maker = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> grade = const Value.absent(),
                Value<String?> modelCode = const Value.absent(),
                Value<String?> catalogMakerId = const Value.absent(),
                Value<String?> generationCode = const Value.absent(),
                Value<String?> generationPhase = const Value.absent(),
                Value<int?> modelYear = const Value.absent(),
                Value<DateTime?> firstRegistrationDate = const Value.absent(),
                Value<int?> displacementCc = const Value.absent(),
                Value<bool> isCargo = const Value.absent(),
                Value<String?> plateRegion = const Value.absent(),
                Value<String?> plateClass = const Value.absent(),
                Value<String?> plateKana = const Value.absent(),
                Value<String?> plateNumber = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<FuelType> fuelType = const Value.absent(),
                Value<double?> tankCapacityL = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<double?> purchaseOdometerKm = const Value.absent(),
                Value<int?> purchasePrice = const Value.absent(),
                Value<double> currentOdometerKm = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isSevereCondition = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                kind: kind,
                maker: maker,
                model: model,
                grade: grade,
                modelCode: modelCode,
                catalogMakerId: catalogMakerId,
                generationCode: generationCode,
                generationPhase: generationPhase,
                modelYear: modelYear,
                firstRegistrationDate: firstRegistrationDate,
                displacementCc: displacementCc,
                isCargo: isCargo,
                plateRegion: plateRegion,
                plateClass: plateClass,
                plateKana: plateKana,
                plateNumber: plateNumber,
                color: color,
                fuelType: fuelType,
                tankCapacityL: tankCapacityL,
                purchaseDate: purchaseDate,
                purchaseOdometerKm: purchaseOdometerKm,
                purchasePrice: purchasePrice,
                currentOdometerKm: currentOdometerKm,
                photoPath: photoPath,
                isArchived: isArchived,
                isSevereCondition: isSevereCondition,
                sortOrder: sortOrder,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                required VehicleKind kind,
                Value<String?> maker = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> grade = const Value.absent(),
                Value<String?> modelCode = const Value.absent(),
                Value<String?> catalogMakerId = const Value.absent(),
                Value<String?> generationCode = const Value.absent(),
                Value<String?> generationPhase = const Value.absent(),
                Value<int?> modelYear = const Value.absent(),
                Value<DateTime?> firstRegistrationDate = const Value.absent(),
                Value<int?> displacementCc = const Value.absent(),
                Value<bool> isCargo = const Value.absent(),
                Value<String?> plateRegion = const Value.absent(),
                Value<String?> plateClass = const Value.absent(),
                Value<String?> plateKana = const Value.absent(),
                Value<String?> plateNumber = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<FuelType> fuelType = const Value.absent(),
                Value<double?> tankCapacityL = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<double?> purchaseOdometerKm = const Value.absent(),
                Value<int?> purchasePrice = const Value.absent(),
                Value<double> currentOdometerKm = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isSevereCondition = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                kind: kind,
                maker: maker,
                model: model,
                grade: grade,
                modelCode: modelCode,
                catalogMakerId: catalogMakerId,
                generationCode: generationCode,
                generationPhase: generationPhase,
                modelYear: modelYear,
                firstRegistrationDate: firstRegistrationDate,
                displacementCc: displacementCc,
                isCargo: isCargo,
                plateRegion: plateRegion,
                plateClass: plateClass,
                plateKana: plateKana,
                plateNumber: plateNumber,
                color: color,
                fuelType: fuelType,
                tankCapacityL: tankCapacityL,
                purchaseDate: purchaseDate,
                purchaseOdometerKm: purchaseOdometerKm,
                purchasePrice: purchasePrice,
                currentOdometerKm: currentOdometerKm,
                photoPath: photoPath,
                isArchived: isArchived,
                isSevereCondition: isSevereCondition,
                sortOrder: sortOrder,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$VehiclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                vehiclePartSpecsRefs = false,
                odometerReadingsRefs = false,
                fuelRecordsRefs = false,
                maintenanceItemsRefs = false,
                maintenanceRecordsRefs = false,
                partPresetsRefs = false,
                legalEventsRefs = false,
                expensesRefs = false,
                obdReadingsRefs = false,
                obdTroubleCodesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (vehiclePartSpecsRefs) db.vehiclePartSpecs,
                    if (odometerReadingsRefs) db.odometerReadings,
                    if (fuelRecordsRefs) db.fuelRecords,
                    if (maintenanceItemsRefs) db.maintenanceItems,
                    if (maintenanceRecordsRefs) db.maintenanceRecords,
                    if (partPresetsRefs) db.partPresets,
                    if (legalEventsRefs) db.legalEvents,
                    if (expensesRefs) db.expenses,
                    if (obdReadingsRefs) db.obdReadings,
                    if (obdTroubleCodesRefs) db.obdTroubleCodes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (vehiclePartSpecsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          VehiclePartSpec
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._vehiclePartSpecsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).vehiclePartSpecsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (odometerReadingsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          OdometerReading
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._odometerReadingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).odometerReadingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (fuelRecordsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          FuelRecord
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._fuelRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).fuelRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (maintenanceItemsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          MaintenanceItem
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._maintenanceItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenanceItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (maintenanceRecordsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          MaintenanceRecord
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._maintenanceRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenanceRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (partPresetsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          PartPreset
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._partPresetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).partPresetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (legalEventsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          LegalEvent
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._legalEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).legalEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          Expense
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (obdReadingsRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          ObdReading
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._obdReadingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).obdReadingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (obdTroubleCodesRefs)
                        await $_getPrefetchedData<
                          Vehicle,
                          $VehiclesTable,
                          ObdTroubleCode
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._obdTroubleCodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).obdTroubleCodesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.vehicleId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclesTable,
      Vehicle,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (Vehicle, $$VehiclesTableReferences),
      Vehicle,
      PrefetchHooks Function({
        bool vehiclePartSpecsRefs,
        bool odometerReadingsRefs,
        bool fuelRecordsRefs,
        bool maintenanceItemsRefs,
        bool maintenanceRecordsRefs,
        bool partPresetsRefs,
        bool legalEventsRefs,
        bool expensesRefs,
        bool obdReadingsRefs,
        bool obdTroubleCodesRefs,
      })
    >;
typedef $$VehiclePartSpecsTableCreateCompanionBuilder =
    VehiclePartSpecsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      Value<int?> wiperDriverMm,
      Value<int?> wiperPassengerMm,
      Value<int?> wiperRearMm,
      Value<String?> wiperAttachment,
      Value<String?> batteryModel,
      Value<String?> oilViscosity,
      Value<String?> oilSpec,
      Value<double?> oilCapacityL,
      Value<String?> tireSize,
      Value<String?> engineAirFilterNo,
      Value<String?> cabinAirFilterNo,
      Value<String?> sparkPlugModel,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$VehiclePartSpecsTableUpdateCompanionBuilder =
    VehiclePartSpecsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<int?> wiperDriverMm,
      Value<int?> wiperPassengerMm,
      Value<int?> wiperRearMm,
      Value<String?> wiperAttachment,
      Value<String?> batteryModel,
      Value<String?> oilViscosity,
      Value<String?> oilSpec,
      Value<double?> oilCapacityL,
      Value<String?> tireSize,
      Value<String?> engineAirFilterNo,
      Value<String?> cabinAirFilterNo,
      Value<String?> sparkPlugModel,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$VehiclePartSpecsTableReferences
    extends
        BaseReferences<_$AppDatabase, $VehiclePartSpecsTable, VehiclePartSpec> {
  $$VehiclePartSpecsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('vehicle_part_specs__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VehiclePartSpecsTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclePartSpecsTable> {
  $$VehiclePartSpecsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wiperDriverMm => $composableBuilder(
    column: $table.wiperDriverMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wiperPassengerMm => $composableBuilder(
    column: $table.wiperPassengerMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wiperRearMm => $composableBuilder(
    column: $table.wiperRearMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wiperAttachment => $composableBuilder(
    column: $table.wiperAttachment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batteryModel => $composableBuilder(
    column: $table.batteryModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oilViscosity => $composableBuilder(
    column: $table.oilViscosity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oilSpec => $composableBuilder(
    column: $table.oilSpec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get oilCapacityL => $composableBuilder(
    column: $table.oilCapacityL,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tireSize => $composableBuilder(
    column: $table.tireSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineAirFilterNo => $composableBuilder(
    column: $table.engineAirFilterNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cabinAirFilterNo => $composableBuilder(
    column: $table.cabinAirFilterNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sparkPlugModel => $composableBuilder(
    column: $table.sparkPlugModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehiclePartSpecsTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclePartSpecsTable> {
  $$VehiclePartSpecsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wiperDriverMm => $composableBuilder(
    column: $table.wiperDriverMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wiperPassengerMm => $composableBuilder(
    column: $table.wiperPassengerMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wiperRearMm => $composableBuilder(
    column: $table.wiperRearMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wiperAttachment => $composableBuilder(
    column: $table.wiperAttachment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batteryModel => $composableBuilder(
    column: $table.batteryModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oilViscosity => $composableBuilder(
    column: $table.oilViscosity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oilSpec => $composableBuilder(
    column: $table.oilSpec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get oilCapacityL => $composableBuilder(
    column: $table.oilCapacityL,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tireSize => $composableBuilder(
    column: $table.tireSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineAirFilterNo => $composableBuilder(
    column: $table.engineAirFilterNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cabinAirFilterNo => $composableBuilder(
    column: $table.cabinAirFilterNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sparkPlugModel => $composableBuilder(
    column: $table.sparkPlugModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehiclePartSpecsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclePartSpecsTable> {
  $$VehiclePartSpecsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get wiperDriverMm => $composableBuilder(
    column: $table.wiperDriverMm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wiperPassengerMm => $composableBuilder(
    column: $table.wiperPassengerMm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wiperRearMm => $composableBuilder(
    column: $table.wiperRearMm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wiperAttachment => $composableBuilder(
    column: $table.wiperAttachment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get batteryModel => $composableBuilder(
    column: $table.batteryModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oilViscosity => $composableBuilder(
    column: $table.oilViscosity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oilSpec =>
      $composableBuilder(column: $table.oilSpec, builder: (column) => column);

  GeneratedColumn<double> get oilCapacityL => $composableBuilder(
    column: $table.oilCapacityL,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tireSize =>
      $composableBuilder(column: $table.tireSize, builder: (column) => column);

  GeneratedColumn<String> get engineAirFilterNo => $composableBuilder(
    column: $table.engineAirFilterNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cabinAirFilterNo => $composableBuilder(
    column: $table.cabinAirFilterNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sparkPlugModel => $composableBuilder(
    column: $table.sparkPlugModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VehiclePartSpecsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclePartSpecsTable,
          VehiclePartSpec,
          $$VehiclePartSpecsTableFilterComposer,
          $$VehiclePartSpecsTableOrderingComposer,
          $$VehiclePartSpecsTableAnnotationComposer,
          $$VehiclePartSpecsTableCreateCompanionBuilder,
          $$VehiclePartSpecsTableUpdateCompanionBuilder,
          (VehiclePartSpec, $$VehiclePartSpecsTableReferences),
          VehiclePartSpec,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$VehiclePartSpecsTableTableManager(
    _$AppDatabase db,
    $VehiclePartSpecsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclePartSpecsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclePartSpecsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclePartSpecsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<int?> wiperDriverMm = const Value.absent(),
                Value<int?> wiperPassengerMm = const Value.absent(),
                Value<int?> wiperRearMm = const Value.absent(),
                Value<String?> wiperAttachment = const Value.absent(),
                Value<String?> batteryModel = const Value.absent(),
                Value<String?> oilViscosity = const Value.absent(),
                Value<String?> oilSpec = const Value.absent(),
                Value<double?> oilCapacityL = const Value.absent(),
                Value<String?> tireSize = const Value.absent(),
                Value<String?> engineAirFilterNo = const Value.absent(),
                Value<String?> cabinAirFilterNo = const Value.absent(),
                Value<String?> sparkPlugModel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclePartSpecsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                wiperDriverMm: wiperDriverMm,
                wiperPassengerMm: wiperPassengerMm,
                wiperRearMm: wiperRearMm,
                wiperAttachment: wiperAttachment,
                batteryModel: batteryModel,
                oilViscosity: oilViscosity,
                oilSpec: oilSpec,
                oilCapacityL: oilCapacityL,
                tireSize: tireSize,
                engineAirFilterNo: engineAirFilterNo,
                cabinAirFilterNo: cabinAirFilterNo,
                sparkPlugModel: sparkPlugModel,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                Value<int?> wiperDriverMm = const Value.absent(),
                Value<int?> wiperPassengerMm = const Value.absent(),
                Value<int?> wiperRearMm = const Value.absent(),
                Value<String?> wiperAttachment = const Value.absent(),
                Value<String?> batteryModel = const Value.absent(),
                Value<String?> oilViscosity = const Value.absent(),
                Value<String?> oilSpec = const Value.absent(),
                Value<double?> oilCapacityL = const Value.absent(),
                Value<String?> tireSize = const Value.absent(),
                Value<String?> engineAirFilterNo = const Value.absent(),
                Value<String?> cabinAirFilterNo = const Value.absent(),
                Value<String?> sparkPlugModel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclePartSpecsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                wiperDriverMm: wiperDriverMm,
                wiperPassengerMm: wiperPassengerMm,
                wiperRearMm: wiperRearMm,
                wiperAttachment: wiperAttachment,
                batteryModel: batteryModel,
                oilViscosity: oilViscosity,
                oilSpec: oilSpec,
                oilCapacityL: oilCapacityL,
                tireSize: tireSize,
                engineAirFilterNo: engineAirFilterNo,
                cabinAirFilterNo: cabinAirFilterNo,
                sparkPlugModel: sparkPlugModel,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$VehiclePartSpecsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable:
                                    $$VehiclePartSpecsTableReferences
                                        ._vehicleIdTable(db),
                                referencedColumn:
                                    $$VehiclePartSpecsTableReferences
                                        ._vehicleIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VehiclePartSpecsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclePartSpecsTable,
      VehiclePartSpec,
      $$VehiclePartSpecsTableFilterComposer,
      $$VehiclePartSpecsTableOrderingComposer,
      $$VehiclePartSpecsTableAnnotationComposer,
      $$VehiclePartSpecsTableCreateCompanionBuilder,
      $$VehiclePartSpecsTableUpdateCompanionBuilder,
      (VehiclePartSpec, $$VehiclePartSpecsTableReferences),
      VehiclePartSpec,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$OdometerReadingsTableCreateCompanionBuilder =
    OdometerReadingsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required DateTime recordedAt,
      required double odometerKm,
      required OdometerSource source,
      Value<String?> sourceRecordId,
      Value<int> rowid,
    });
typedef $$OdometerReadingsTableUpdateCompanionBuilder =
    OdometerReadingsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<DateTime> recordedAt,
      Value<double> odometerKm,
      Value<OdometerSource> source,
      Value<String?> sourceRecordId,
      Value<int> rowid,
    });

final class $$OdometerReadingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $OdometerReadingsTable, OdometerReading> {
  $$OdometerReadingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('odometer_readings__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OdometerReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $OdometerReadingsTable> {
  $$OdometerReadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OdometerSource, OdometerSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OdometerReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $OdometerReadingsTable> {
  $$OdometerReadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OdometerReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OdometerReadingsTable> {
  $$OdometerReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OdometerSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OdometerReadingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OdometerReadingsTable,
          OdometerReading,
          $$OdometerReadingsTableFilterComposer,
          $$OdometerReadingsTableOrderingComposer,
          $$OdometerReadingsTableAnnotationComposer,
          $$OdometerReadingsTableCreateCompanionBuilder,
          $$OdometerReadingsTableUpdateCompanionBuilder,
          (OdometerReading, $$OdometerReadingsTableReferences),
          OdometerReading,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$OdometerReadingsTableTableManager(
    _$AppDatabase db,
    $OdometerReadingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OdometerReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OdometerReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OdometerReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<double> odometerKm = const Value.absent(),
                Value<OdometerSource> source = const Value.absent(),
                Value<String?> sourceRecordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OdometerReadingsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                recordedAt: recordedAt,
                odometerKm: odometerKm,
                source: source,
                sourceRecordId: sourceRecordId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required DateTime recordedAt,
                required double odometerKm,
                required OdometerSource source,
                Value<String?> sourceRecordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OdometerReadingsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                recordedAt: recordedAt,
                odometerKm: odometerKm,
                source: source,
                sourceRecordId: sourceRecordId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OdometerReadingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable:
                                    $$OdometerReadingsTableReferences
                                        ._vehicleIdTable(db),
                                referencedColumn:
                                    $$OdometerReadingsTableReferences
                                        ._vehicleIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OdometerReadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OdometerReadingsTable,
      OdometerReading,
      $$OdometerReadingsTableFilterComposer,
      $$OdometerReadingsTableOrderingComposer,
      $$OdometerReadingsTableAnnotationComposer,
      $$OdometerReadingsTableCreateCompanionBuilder,
      $$OdometerReadingsTableUpdateCompanionBuilder,
      (OdometerReading, $$OdometerReadingsTableReferences),
      OdometerReading,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$FuelRecordsTableCreateCompanionBuilder =
    FuelRecordsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required DateTime filledAt,
      required double odometerKm,
      required double volume,
      Value<double?> unitPrice,
      Value<int?> totalCost,
      Value<bool> isFullTank,
      Value<bool> missedPrevious,
      Value<String?> stationName,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$FuelRecordsTableUpdateCompanionBuilder =
    FuelRecordsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<DateTime> filledAt,
      Value<double> odometerKm,
      Value<double> volume,
      Value<double?> unitPrice,
      Value<int?> totalCost,
      Value<bool> isFullTank,
      Value<bool> missedPrevious,
      Value<String?> stationName,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$FuelRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $FuelRecordsTable, FuelRecord> {
  $$FuelRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('fuel_records__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FuelRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FuelRecordsTable> {
  $$FuelRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get filledAt => $composableBuilder(
    column: $table.filledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFullTank => $composableBuilder(
    column: $table.isFullTank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get missedPrevious => $composableBuilder(
    column: $table.missedPrevious,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelRecordsTable> {
  $$FuelRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get filledAt => $composableBuilder(
    column: $table.filledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFullTank => $composableBuilder(
    column: $table.isFullTank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get missedPrevious => $composableBuilder(
    column: $table.missedPrevious,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelRecordsTable> {
  $$FuelRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get filledAt =>
      $composableBuilder(column: $table.filledAt, builder: (column) => column);

  GeneratedColumn<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<int> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<bool> get isFullTank => $composableBuilder(
    column: $table.isFullTank,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get missedPrevious => $composableBuilder(
    column: $table.missedPrevious,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stationName => $composableBuilder(
    column: $table.stationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FuelRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelRecordsTable,
          FuelRecord,
          $$FuelRecordsTableFilterComposer,
          $$FuelRecordsTableOrderingComposer,
          $$FuelRecordsTableAnnotationComposer,
          $$FuelRecordsTableCreateCompanionBuilder,
          $$FuelRecordsTableUpdateCompanionBuilder,
          (FuelRecord, $$FuelRecordsTableReferences),
          FuelRecord,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$FuelRecordsTableTableManager(_$AppDatabase db, $FuelRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<DateTime> filledAt = const Value.absent(),
                Value<double> odometerKm = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<double?> unitPrice = const Value.absent(),
                Value<int?> totalCost = const Value.absent(),
                Value<bool> isFullTank = const Value.absent(),
                Value<bool> missedPrevious = const Value.absent(),
                Value<String?> stationName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuelRecordsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                filledAt: filledAt,
                odometerKm: odometerKm,
                volume: volume,
                unitPrice: unitPrice,
                totalCost: totalCost,
                isFullTank: isFullTank,
                missedPrevious: missedPrevious,
                stationName: stationName,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required DateTime filledAt,
                required double odometerKm,
                required double volume,
                Value<double?> unitPrice = const Value.absent(),
                Value<int?> totalCost = const Value.absent(),
                Value<bool> isFullTank = const Value.absent(),
                Value<bool> missedPrevious = const Value.absent(),
                Value<String?> stationName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuelRecordsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                filledAt: filledAt,
                odometerKm: odometerKm,
                volume: volume,
                unitPrice: unitPrice,
                totalCost: totalCost,
                isFullTank: isFullTank,
                missedPrevious: missedPrevious,
                stationName: stationName,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FuelRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $$FuelRecordsTableReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $$FuelRecordsTableReferences
                                    ._vehicleIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FuelRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelRecordsTable,
      FuelRecord,
      $$FuelRecordsTableFilterComposer,
      $$FuelRecordsTableOrderingComposer,
      $$FuelRecordsTableAnnotationComposer,
      $$FuelRecordsTableCreateCompanionBuilder,
      $$FuelRecordsTableUpdateCompanionBuilder,
      (FuelRecord, $$FuelRecordsTableReferences),
      FuelRecord,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$MaintenanceItemsTableCreateCompanionBuilder =
    MaintenanceItemsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required MaintenanceCategory category,
      Value<String?> customName,
      Value<double?> intervalKm,
      Value<int?> intervalMonths,
      Value<DateTime?> lastReplacedDate,
      Value<double?> lastReplacedOdometerKm,
      Value<bool> isEnabled,
      Value<int> sortOrder,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$MaintenanceItemsTableUpdateCompanionBuilder =
    MaintenanceItemsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<MaintenanceCategory> category,
      Value<String?> customName,
      Value<double?> intervalKm,
      Value<int?> intervalMonths,
      Value<DateTime?> lastReplacedDate,
      Value<double?> lastReplacedOdometerKm,
      Value<bool> isEnabled,
      Value<int> sortOrder,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$MaintenanceItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MaintenanceItemsTable, MaintenanceItem> {
  $$MaintenanceItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('maintenance_items__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MaintenanceRecordsTable, List<MaintenanceRecord>>
  _maintenanceRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.maintenanceRecords,
        aliasName:
            'maintenance_items__id__maintenance_records__maintenance_item_id',
      );

  $$MaintenanceRecordsTableProcessedTableManager get maintenanceRecordsRefs {
    final manager =
        $$MaintenanceRecordsTableTableManager(
          $_db,
          $_db.maintenanceRecords,
        ).filter(
          (f) => f.maintenanceItemId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _maintenanceRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PartPresetsTable, List<PartPreset>>
  _partPresetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.partPresets,
    aliasName: 'maintenance_items__id__part_presets__maintenance_item_id',
  );

  $$PartPresetsTableProcessedTableManager get partPresetsRefs {
    final manager = $$PartPresetsTableTableManager($_db, $_db.partPresets)
        .filter(
          (f) => f.maintenanceItemId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_partPresetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MaintenanceItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceItemsTable> {
  $$MaintenanceItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    MaintenanceCategory,
    MaintenanceCategory,
    String
  >
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get intervalKm => $composableBuilder(
    column: $table.intervalKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalMonths => $composableBuilder(
    column: $table.intervalMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReplacedDate => $composableBuilder(
    column: $table.lastReplacedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastReplacedOdometerKm => $composableBuilder(
    column: $table.lastReplacedOdometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> maintenanceRecordsRefs(
    Expression<bool> Function($$MaintenanceRecordsTableFilterComposer f) f,
  ) {
    final $$MaintenanceRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceRecords,
      getReferencedColumn: (t) => t.maintenanceItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceRecordsTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partPresetsRefs(
    Expression<bool> Function($$PartPresetsTableFilterComposer f) f,
  ) {
    final $$PartPresetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partPresets,
      getReferencedColumn: (t) => t.maintenanceItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartPresetsTableFilterComposer(
            $db: $db,
            $table: $db.partPresets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MaintenanceItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceItemsTable> {
  $$MaintenanceItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get intervalKm => $composableBuilder(
    column: $table.intervalKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMonths => $composableBuilder(
    column: $table.intervalMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReplacedDate => $composableBuilder(
    column: $table.lastReplacedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastReplacedOdometerKm => $composableBuilder(
    column: $table.lastReplacedOdometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceItemsTable> {
  $$MaintenanceItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MaintenanceCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get intervalKm => $composableBuilder(
    column: $table.intervalKm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalMonths => $composableBuilder(
    column: $table.intervalMonths,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReplacedDate => $composableBuilder(
    column: $table.lastReplacedDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastReplacedOdometerKm => $composableBuilder(
    column: $table.lastReplacedOdometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> maintenanceRecordsRefs<T extends Object>(
    Expression<T> Function($$MaintenanceRecordsTableAnnotationComposer a) f,
  ) {
    final $$MaintenanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.maintenanceRecords,
          getReferencedColumn: (t) => t.maintenanceItemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> partPresetsRefs<T extends Object>(
    Expression<T> Function($$PartPresetsTableAnnotationComposer a) f,
  ) {
    final $$PartPresetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partPresets,
      getReferencedColumn: (t) => t.maintenanceItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartPresetsTableAnnotationComposer(
            $db: $db,
            $table: $db.partPresets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MaintenanceItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenanceItemsTable,
          MaintenanceItem,
          $$MaintenanceItemsTableFilterComposer,
          $$MaintenanceItemsTableOrderingComposer,
          $$MaintenanceItemsTableAnnotationComposer,
          $$MaintenanceItemsTableCreateCompanionBuilder,
          $$MaintenanceItemsTableUpdateCompanionBuilder,
          (MaintenanceItem, $$MaintenanceItemsTableReferences),
          MaintenanceItem,
          PrefetchHooks Function({
            bool vehicleId,
            bool maintenanceRecordsRefs,
            bool partPresetsRefs,
          })
        > {
  $$MaintenanceItemsTableTableManager(
    _$AppDatabase db,
    $MaintenanceItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<MaintenanceCategory> category = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<double?> intervalKm = const Value.absent(),
                Value<int?> intervalMonths = const Value.absent(),
                Value<DateTime?> lastReplacedDate = const Value.absent(),
                Value<double?> lastReplacedOdometerKm = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceItemsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                category: category,
                customName: customName,
                intervalKm: intervalKm,
                intervalMonths: intervalMonths,
                lastReplacedDate: lastReplacedDate,
                lastReplacedOdometerKm: lastReplacedOdometerKm,
                isEnabled: isEnabled,
                sortOrder: sortOrder,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required MaintenanceCategory category,
                Value<String?> customName = const Value.absent(),
                Value<double?> intervalKm = const Value.absent(),
                Value<int?> intervalMonths = const Value.absent(),
                Value<DateTime?> lastReplacedDate = const Value.absent(),
                Value<double?> lastReplacedOdometerKm = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceItemsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                category: category,
                customName: customName,
                intervalKm: intervalKm,
                intervalMonths: intervalMonths,
                lastReplacedDate: lastReplacedDate,
                lastReplacedOdometerKm: lastReplacedOdometerKm,
                isEnabled: isEnabled,
                sortOrder: sortOrder,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MaintenanceItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                vehicleId = false,
                maintenanceRecordsRefs = false,
                partPresetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (maintenanceRecordsRefs) db.maintenanceRecords,
                    if (partPresetsRefs) db.partPresets,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (vehicleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.vehicleId,
                                    referencedTable:
                                        $$MaintenanceItemsTableReferences
                                            ._vehicleIdTable(db),
                                    referencedColumn:
                                        $$MaintenanceItemsTableReferences
                                            ._vehicleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (maintenanceRecordsRefs)
                        await $_getPrefetchedData<
                          MaintenanceItem,
                          $MaintenanceItemsTable,
                          MaintenanceRecord
                        >(
                          currentTable: table,
                          referencedTable: $$MaintenanceItemsTableReferences
                              ._maintenanceRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MaintenanceItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenanceRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.maintenanceItemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (partPresetsRefs)
                        await $_getPrefetchedData<
                          MaintenanceItem,
                          $MaintenanceItemsTable,
                          PartPreset
                        >(
                          currentTable: table,
                          referencedTable: $$MaintenanceItemsTableReferences
                              ._partPresetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MaintenanceItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).partPresetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.maintenanceItemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MaintenanceItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenanceItemsTable,
      MaintenanceItem,
      $$MaintenanceItemsTableFilterComposer,
      $$MaintenanceItemsTableOrderingComposer,
      $$MaintenanceItemsTableAnnotationComposer,
      $$MaintenanceItemsTableCreateCompanionBuilder,
      $$MaintenanceItemsTableUpdateCompanionBuilder,
      (MaintenanceItem, $$MaintenanceItemsTableReferences),
      MaintenanceItem,
      PrefetchHooks Function({
        bool vehicleId,
        bool maintenanceRecordsRefs,
        bool partPresetsRefs,
      })
    >;
typedef $$MaintenanceRecordsTableCreateCompanionBuilder =
    MaintenanceRecordsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      Value<String?> maintenanceItemId,
      required DateTime performedAt,
      required double odometerKm,
      required String title,
      Value<String?> detail,
      Value<int?> cost,
      Value<String?> shopName,
      Value<bool> isDiy,
      Value<String?> photoPaths,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$MaintenanceRecordsTableUpdateCompanionBuilder =
    MaintenanceRecordsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<String?> maintenanceItemId,
      Value<DateTime> performedAt,
      Value<double> odometerKm,
      Value<String> title,
      Value<String?> detail,
      Value<int?> cost,
      Value<String?> shopName,
      Value<bool> isDiy,
      Value<String?> photoPaths,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$MaintenanceRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MaintenanceRecordsTable,
          MaintenanceRecord
        > {
  $$MaintenanceRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('maintenance_records__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MaintenanceItemsTable _maintenanceItemIdTable(_$AppDatabase db) =>
      db.maintenanceItems.createAlias(
        'maintenance_records__maintenance_item_id__maintenance_items__id',
      );

  $$MaintenanceItemsTableProcessedTableManager? get maintenanceItemId {
    final $_column = $_itemColumn<String>('maintenance_item_id');
    if ($_column == null) return null;
    final manager = $$MaintenanceItemsTableTableManager(
      $_db,
      $_db.maintenanceItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_maintenanceItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MaintenanceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceRecordsTable> {
  $$MaintenanceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDiy => $composableBuilder(
    column: $table.isDiy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPaths => $composableBuilder(
    column: $table.photoPaths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceItemsTableFilterComposer get maintenanceItemId {
    final $$MaintenanceItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceItemId,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceRecordsTable> {
  $$MaintenanceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDiy => $composableBuilder(
    column: $table.isDiy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPaths => $composableBuilder(
    column: $table.photoPaths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceItemsTableOrderingComposer get maintenanceItemId {
    final $$MaintenanceItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceItemId,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableOrderingComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceRecordsTable> {
  $$MaintenanceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get odometerKm => $composableBuilder(
    column: $table.odometerKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<bool> get isDiy =>
      $composableBuilder(column: $table.isDiy, builder: (column) => column);

  GeneratedColumn<String> get photoPaths => $composableBuilder(
    column: $table.photoPaths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceItemsTableAnnotationComposer get maintenanceItemId {
    final $$MaintenanceItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceItemId,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenanceRecordsTable,
          MaintenanceRecord,
          $$MaintenanceRecordsTableFilterComposer,
          $$MaintenanceRecordsTableOrderingComposer,
          $$MaintenanceRecordsTableAnnotationComposer,
          $$MaintenanceRecordsTableCreateCompanionBuilder,
          $$MaintenanceRecordsTableUpdateCompanionBuilder,
          (MaintenanceRecord, $$MaintenanceRecordsTableReferences),
          MaintenanceRecord,
          PrefetchHooks Function({bool vehicleId, bool maintenanceItemId})
        > {
  $$MaintenanceRecordsTableTableManager(
    _$AppDatabase db,
    $MaintenanceRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String?> maintenanceItemId = const Value.absent(),
                Value<DateTime> performedAt = const Value.absent(),
                Value<double> odometerKm = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<bool> isDiy = const Value.absent(),
                Value<String?> photoPaths = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceRecordsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                maintenanceItemId: maintenanceItemId,
                performedAt: performedAt,
                odometerKm: odometerKm,
                title: title,
                detail: detail,
                cost: cost,
                shopName: shopName,
                isDiy: isDiy,
                photoPaths: photoPaths,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                Value<String?> maintenanceItemId = const Value.absent(),
                required DateTime performedAt,
                required double odometerKm,
                required String title,
                Value<String?> detail = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<bool> isDiy = const Value.absent(),
                Value<String?> photoPaths = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceRecordsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                maintenanceItemId: maintenanceItemId,
                performedAt: performedAt,
                odometerKm: odometerKm,
                title: title,
                detail: detail,
                cost: cost,
                shopName: shopName,
                isDiy: isDiy,
                photoPaths: photoPaths,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MaintenanceRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({vehicleId = false, maintenanceItemId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (vehicleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.vehicleId,
                                    referencedTable:
                                        $$MaintenanceRecordsTableReferences
                                            ._vehicleIdTable(db),
                                    referencedColumn:
                                        $$MaintenanceRecordsTableReferences
                                            ._vehicleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (maintenanceItemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.maintenanceItemId,
                                    referencedTable:
                                        $$MaintenanceRecordsTableReferences
                                            ._maintenanceItemIdTable(db),
                                    referencedColumn:
                                        $$MaintenanceRecordsTableReferences
                                            ._maintenanceItemIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MaintenanceRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenanceRecordsTable,
      MaintenanceRecord,
      $$MaintenanceRecordsTableFilterComposer,
      $$MaintenanceRecordsTableOrderingComposer,
      $$MaintenanceRecordsTableAnnotationComposer,
      $$MaintenanceRecordsTableCreateCompanionBuilder,
      $$MaintenanceRecordsTableUpdateCompanionBuilder,
      (MaintenanceRecord, $$MaintenanceRecordsTableReferences),
      MaintenanceRecord,
      PrefetchHooks Function({bool vehicleId, bool maintenanceItemId})
    >;
typedef $$PartPresetsTableCreateCompanionBuilder =
    PartPresetsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      Value<String?> maintenanceItemId,
      required String title,
      Value<String?> url,
      Value<String?> shopName,
      Value<String?> partNumber,
      Value<int?> price,
      Value<String?> note,
      Value<bool> isPreferred,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$PartPresetsTableUpdateCompanionBuilder =
    PartPresetsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<String?> maintenanceItemId,
      Value<String> title,
      Value<String?> url,
      Value<String?> shopName,
      Value<String?> partNumber,
      Value<int?> price,
      Value<String?> note,
      Value<bool> isPreferred,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$PartPresetsTableReferences
    extends BaseReferences<_$AppDatabase, $PartPresetsTable, PartPreset> {
  $$PartPresetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('part_presets__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MaintenanceItemsTable _maintenanceItemIdTable(_$AppDatabase db) => db
      .maintenanceItems
      .createAlias('part_presets__maintenance_item_id__maintenance_items__id');

  $$MaintenanceItemsTableProcessedTableManager? get maintenanceItemId {
    final $_column = $_itemColumn<String>('maintenance_item_id');
    if ($_column == null) return null;
    final manager = $$MaintenanceItemsTableTableManager(
      $_db,
      $_db.maintenanceItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_maintenanceItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PartPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $PartPresetsTable> {
  $$PartPresetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partNumber => $composableBuilder(
    column: $table.partNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPreferred => $composableBuilder(
    column: $table.isPreferred,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceItemsTableFilterComposer get maintenanceItemId {
    final $$MaintenanceItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceItemId,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $PartPresetsTable> {
  $$PartPresetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partNumber => $composableBuilder(
    column: $table.partNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPreferred => $composableBuilder(
    column: $table.isPreferred,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceItemsTableOrderingComposer get maintenanceItemId {
    final $$MaintenanceItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceItemId,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableOrderingComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartPresetsTable> {
  $$PartPresetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<String> get partNumber => $composableBuilder(
    column: $table.partNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isPreferred => $composableBuilder(
    column: $table.isPreferred,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceItemsTableAnnotationComposer get maintenanceItemId {
    final $$MaintenanceItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceItemId,
      referencedTable: $db.maintenanceItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartPresetsTable,
          PartPreset,
          $$PartPresetsTableFilterComposer,
          $$PartPresetsTableOrderingComposer,
          $$PartPresetsTableAnnotationComposer,
          $$PartPresetsTableCreateCompanionBuilder,
          $$PartPresetsTableUpdateCompanionBuilder,
          (PartPreset, $$PartPresetsTableReferences),
          PartPreset,
          PrefetchHooks Function({bool vehicleId, bool maintenanceItemId})
        > {
  $$PartPresetsTableTableManager(_$AppDatabase db, $PartPresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String?> maintenanceItemId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<String?> partNumber = const Value.absent(),
                Value<int?> price = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isPreferred = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartPresetsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                maintenanceItemId: maintenanceItemId,
                title: title,
                url: url,
                shopName: shopName,
                partNumber: partNumber,
                price: price,
                note: note,
                isPreferred: isPreferred,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                Value<String?> maintenanceItemId = const Value.absent(),
                required String title,
                Value<String?> url = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<String?> partNumber = const Value.absent(),
                Value<int?> price = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> isPreferred = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartPresetsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                maintenanceItemId: maintenanceItemId,
                title: title,
                url: url,
                shopName: shopName,
                partNumber: partNumber,
                price: price,
                note: note,
                isPreferred: isPreferred,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PartPresetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({vehicleId = false, maintenanceItemId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (vehicleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.vehicleId,
                                    referencedTable:
                                        $$PartPresetsTableReferences
                                            ._vehicleIdTable(db),
                                    referencedColumn:
                                        $$PartPresetsTableReferences
                                            ._vehicleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (maintenanceItemId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.maintenanceItemId,
                                    referencedTable:
                                        $$PartPresetsTableReferences
                                            ._maintenanceItemIdTable(db),
                                    referencedColumn:
                                        $$PartPresetsTableReferences
                                            ._maintenanceItemIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PartPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartPresetsTable,
      PartPreset,
      $$PartPresetsTableFilterComposer,
      $$PartPresetsTableOrderingComposer,
      $$PartPresetsTableAnnotationComposer,
      $$PartPresetsTableCreateCompanionBuilder,
      $$PartPresetsTableUpdateCompanionBuilder,
      (PartPreset, $$PartPresetsTableReferences),
      PartPreset,
      PrefetchHooks Function({bool vehicleId, bool maintenanceItemId})
    >;
typedef $$LegalEventsTableCreateCompanionBuilder =
    LegalEventsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required LegalEventType type,
      Value<String?> title,
      Value<DateTime?> dueDate,
      Value<DateTime?> lastDoneDate,
      Value<int?> recurrenceMonths,
      Value<int?> lastCost,
      Value<bool> isEnabled,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$LegalEventsTableUpdateCompanionBuilder =
    LegalEventsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<LegalEventType> type,
      Value<String?> title,
      Value<DateTime?> dueDate,
      Value<DateTime?> lastDoneDate,
      Value<int?> recurrenceMonths,
      Value<int?> lastCost,
      Value<bool> isEnabled,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$LegalEventsTableReferences
    extends BaseReferences<_$AppDatabase, $LegalEventsTable, LegalEvent> {
  $$LegalEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('legal_events__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LegalEventsTableFilterComposer
    extends Composer<_$AppDatabase, $LegalEventsTable> {
  $$LegalEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LegalEventType, LegalEventType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastDoneDate => $composableBuilder(
    column: $table.lastDoneDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceMonths => $composableBuilder(
    column: $table.recurrenceMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCost => $composableBuilder(
    column: $table.lastCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LegalEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $LegalEventsTable> {
  $$LegalEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastDoneDate => $composableBuilder(
    column: $table.lastDoneDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceMonths => $composableBuilder(
    column: $table.recurrenceMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCost => $composableBuilder(
    column: $table.lastCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LegalEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LegalEventsTable> {
  $$LegalEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LegalEventType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get lastDoneDate => $composableBuilder(
    column: $table.lastDoneDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceMonths => $composableBuilder(
    column: $table.recurrenceMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCost =>
      $composableBuilder(column: $table.lastCost, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LegalEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LegalEventsTable,
          LegalEvent,
          $$LegalEventsTableFilterComposer,
          $$LegalEventsTableOrderingComposer,
          $$LegalEventsTableAnnotationComposer,
          $$LegalEventsTableCreateCompanionBuilder,
          $$LegalEventsTableUpdateCompanionBuilder,
          (LegalEvent, $$LegalEventsTableReferences),
          LegalEvent,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$LegalEventsTableTableManager(_$AppDatabase db, $LegalEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LegalEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LegalEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LegalEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<LegalEventType> type = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime?> lastDoneDate = const Value.absent(),
                Value<int?> recurrenceMonths = const Value.absent(),
                Value<int?> lastCost = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LegalEventsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                type: type,
                title: title,
                dueDate: dueDate,
                lastDoneDate: lastDoneDate,
                recurrenceMonths: recurrenceMonths,
                lastCost: lastCost,
                isEnabled: isEnabled,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required LegalEventType type,
                Value<String?> title = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime?> lastDoneDate = const Value.absent(),
                Value<int?> recurrenceMonths = const Value.absent(),
                Value<int?> lastCost = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LegalEventsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                type: type,
                title: title,
                dueDate: dueDate,
                lastDoneDate: lastDoneDate,
                recurrenceMonths: recurrenceMonths,
                lastCost: lastCost,
                isEnabled: isEnabled,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LegalEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $$LegalEventsTableReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $$LegalEventsTableReferences
                                    ._vehicleIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LegalEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LegalEventsTable,
      LegalEvent,
      $$LegalEventsTableFilterComposer,
      $$LegalEventsTableOrderingComposer,
      $$LegalEventsTableAnnotationComposer,
      $$LegalEventsTableCreateCompanionBuilder,
      $$LegalEventsTableUpdateCompanionBuilder,
      (LegalEvent, $$LegalEventsTableReferences),
      LegalEvent,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$ExpensesTableCreateCompanionBuilder =
    ExpensesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required ExpenseCategory category,
      required DateTime spentAt,
      required int amount,
      required String title,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$ExpensesTableUpdateCompanionBuilder =
    ExpensesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<ExpenseCategory> category,
      Value<DateTime> spentAt,
      Value<int> amount,
      Value<String> title,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$ExpensesTableReferences
    extends BaseReferences<_$AppDatabase, $ExpensesTable, Expense> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('expenses__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ExpenseCategory, ExpenseCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ExpenseCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          Expense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (Expense, $$ExpensesTableReferences),
          Expense,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<ExpenseCategory> category = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                category: category,
                spentAt: spentAt,
                amount: amount,
                title: title,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required ExpenseCategory category,
                required DateTime spentAt,
                required int amount,
                required String title,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                category: category,
                spentAt: spentAt,
                amount: amount,
                title: title,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $$ExpensesTableReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $$ExpensesTableReferences
                                    ._vehicleIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      Expense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (Expense, $$ExpensesTableReferences),
      Expense,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$ObdReadingsTableCreateCompanionBuilder =
    ObdReadingsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required DateTime recordedAt,
      required String pid,
      required String pidLabel,
      required double value,
      required String unit,
      Value<int> rowid,
    });
typedef $$ObdReadingsTableUpdateCompanionBuilder =
    ObdReadingsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<DateTime> recordedAt,
      Value<String> pid,
      Value<String> pidLabel,
      Value<double> value,
      Value<String> unit,
      Value<int> rowid,
    });

final class $$ObdReadingsTableReferences
    extends BaseReferences<_$AppDatabase, $ObdReadingsTable, ObdReading> {
  $$ObdReadingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('obd_readings__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObdReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $ObdReadingsTable> {
  $$ObdReadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pid => $composableBuilder(
    column: $table.pid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pidLabel => $composableBuilder(
    column: $table.pidLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObdReadingsTable> {
  $$ObdReadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pid => $composableBuilder(
    column: $table.pid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pidLabel => $composableBuilder(
    column: $table.pidLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObdReadingsTable> {
  $$ObdReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pid =>
      $composableBuilder(column: $table.pid, builder: (column) => column);

  GeneratedColumn<String> get pidLabel =>
      $composableBuilder(column: $table.pidLabel, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdReadingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObdReadingsTable,
          ObdReading,
          $$ObdReadingsTableFilterComposer,
          $$ObdReadingsTableOrderingComposer,
          $$ObdReadingsTableAnnotationComposer,
          $$ObdReadingsTableCreateCompanionBuilder,
          $$ObdReadingsTableUpdateCompanionBuilder,
          (ObdReading, $$ObdReadingsTableReferences),
          ObdReading,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ObdReadingsTableTableManager(_$AppDatabase db, $ObdReadingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObdReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObdReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObdReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String> pid = const Value.absent(),
                Value<String> pidLabel = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObdReadingsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                recordedAt: recordedAt,
                pid: pid,
                pidLabel: pidLabel,
                value: value,
                unit: unit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required DateTime recordedAt,
                required String pid,
                required String pidLabel,
                required double value,
                required String unit,
                Value<int> rowid = const Value.absent(),
              }) => ObdReadingsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                recordedAt: recordedAt,
                pid: pid,
                pidLabel: pidLabel,
                value: value,
                unit: unit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ObdReadingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable: $$ObdReadingsTableReferences
                                    ._vehicleIdTable(db),
                                referencedColumn: $$ObdReadingsTableReferences
                                    ._vehicleIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ObdReadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObdReadingsTable,
      ObdReading,
      $$ObdReadingsTableFilterComposer,
      $$ObdReadingsTableOrderingComposer,
      $$ObdReadingsTableAnnotationComposer,
      $$ObdReadingsTableCreateCompanionBuilder,
      $$ObdReadingsTableUpdateCompanionBuilder,
      (ObdReading, $$ObdReadingsTableReferences),
      ObdReading,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$ObdTroubleCodesTableCreateCompanionBuilder =
    ObdTroubleCodesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String vehicleId,
      required String code,
      Value<String?> description,
      required DateTime detectedAt,
      Value<DateTime?> clearedAt,
      Value<int> rowid,
    });
typedef $$ObdTroubleCodesTableUpdateCompanionBuilder =
    ObdTroubleCodesCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> vehicleId,
      Value<String> code,
      Value<String?> description,
      Value<DateTime> detectedAt,
      Value<DateTime?> clearedAt,
      Value<int> rowid,
    });

final class $$ObdTroubleCodesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ObdTroubleCodesTable, ObdTroubleCode> {
  $$ObdTroubleCodesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$AppDatabase db) =>
      db.vehicles.createAlias('obd_trouble_codes__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObdTroubleCodesTableFilterComposer
    extends Composer<_$AppDatabase, $ObdTroubleCodesTable> {
  $$ObdTroubleCodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clearedAt => $composableBuilder(
    column: $table.clearedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdTroubleCodesTableOrderingComposer
    extends Composer<_$AppDatabase, $ObdTroubleCodesTable> {
  $$ObdTroubleCodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clearedAt => $composableBuilder(
    column: $table.clearedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdTroubleCodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObdTroubleCodesTable> {
  $$ObdTroubleCodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get clearedAt =>
      $composableBuilder(column: $table.clearedAt, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObdTroubleCodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObdTroubleCodesTable,
          ObdTroubleCode,
          $$ObdTroubleCodesTableFilterComposer,
          $$ObdTroubleCodesTableOrderingComposer,
          $$ObdTroubleCodesTableAnnotationComposer,
          $$ObdTroubleCodesTableCreateCompanionBuilder,
          $$ObdTroubleCodesTableUpdateCompanionBuilder,
          (ObdTroubleCode, $$ObdTroubleCodesTableReferences),
          ObdTroubleCode,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ObdTroubleCodesTableTableManager(
    _$AppDatabase db,
    $ObdTroubleCodesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObdTroubleCodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObdTroubleCodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObdTroubleCodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<DateTime?> clearedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObdTroubleCodesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                code: code,
                description: description,
                detectedAt: detectedAt,
                clearedAt: clearedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String vehicleId,
                required String code,
                Value<String?> description = const Value.absent(),
                required DateTime detectedAt,
                Value<DateTime?> clearedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObdTroubleCodesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                vehicleId: vehicleId,
                code: code,
                description: description,
                detectedAt: detectedAt,
                clearedAt: clearedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ObdTroubleCodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (vehicleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.vehicleId,
                                referencedTable:
                                    $$ObdTroubleCodesTableReferences
                                        ._vehicleIdTable(db),
                                referencedColumn:
                                    $$ObdTroubleCodesTableReferences
                                        ._vehicleIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ObdTroubleCodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObdTroubleCodesTable,
      ObdTroubleCode,
      $$ObdTroubleCodesTableFilterComposer,
      $$ObdTroubleCodesTableOrderingComposer,
      $$ObdTroubleCodesTableAnnotationComposer,
      $$ObdTroubleCodesTableCreateCompanionBuilder,
      $$ObdTroubleCodesTableUpdateCompanionBuilder,
      (ObdTroubleCode, $$ObdTroubleCodesTableReferences),
      ObdTroubleCode,
      PrefetchHooks Function({bool vehicleId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$VehiclePartSpecsTableTableManager get vehiclePartSpecs =>
      $$VehiclePartSpecsTableTableManager(_db, _db.vehiclePartSpecs);
  $$OdometerReadingsTableTableManager get odometerReadings =>
      $$OdometerReadingsTableTableManager(_db, _db.odometerReadings);
  $$FuelRecordsTableTableManager get fuelRecords =>
      $$FuelRecordsTableTableManager(_db, _db.fuelRecords);
  $$MaintenanceItemsTableTableManager get maintenanceItems =>
      $$MaintenanceItemsTableTableManager(_db, _db.maintenanceItems);
  $$MaintenanceRecordsTableTableManager get maintenanceRecords =>
      $$MaintenanceRecordsTableTableManager(_db, _db.maintenanceRecords);
  $$PartPresetsTableTableManager get partPresets =>
      $$PartPresetsTableTableManager(_db, _db.partPresets);
  $$LegalEventsTableTableManager get legalEvents =>
      $$LegalEventsTableTableManager(_db, _db.legalEvents);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$ObdReadingsTableTableManager get obdReadings =>
      $$ObdReadingsTableTableManager(_db, _db.obdReadings);
  $$ObdTroubleCodesTableTableManager get obdTroubleCodes =>
      $$ObdTroubleCodesTableTableManager(_db, _db.obdTroubleCodes);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
