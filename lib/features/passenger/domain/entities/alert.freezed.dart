// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AlertEntity {

 String get alertId; String get vehicleId; String get busName; double get radiusKm; bool get isActive; DateTime get createdAt; DateTime? get lastTriggeredAt;
/// Create a copy of AlertEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertEntityCopyWith<AlertEntity> get copyWith => _$AlertEntityCopyWithImpl<AlertEntity>(this as AlertEntity, _$identity);

  /// Serializes this AlertEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertEntity&&(identical(other.alertId, alertId) || other.alertId == alertId)&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.busName, busName) || other.busName == busName)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastTriggeredAt, lastTriggeredAt) || other.lastTriggeredAt == lastTriggeredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,alertId,vehicleId,busName,radiusKm,isActive,createdAt,lastTriggeredAt);

@override
String toString() {
  return 'AlertEntity(alertId: $alertId, vehicleId: $vehicleId, busName: $busName, radiusKm: $radiusKm, isActive: $isActive, createdAt: $createdAt, lastTriggeredAt: $lastTriggeredAt)';
}


}

/// @nodoc
abstract mixin class $AlertEntityCopyWith<$Res>  {
  factory $AlertEntityCopyWith(AlertEntity value, $Res Function(AlertEntity) _then) = _$AlertEntityCopyWithImpl;
@useResult
$Res call({
 String alertId, String vehicleId, String busName, double radiusKm, bool isActive, DateTime createdAt, DateTime? lastTriggeredAt
});




}
/// @nodoc
class _$AlertEntityCopyWithImpl<$Res>
    implements $AlertEntityCopyWith<$Res> {
  _$AlertEntityCopyWithImpl(this._self, this._then);

  final AlertEntity _self;
  final $Res Function(AlertEntity) _then;

/// Create a copy of AlertEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alertId = null,Object? vehicleId = null,Object? busName = null,Object? radiusKm = null,Object? isActive = null,Object? createdAt = null,Object? lastTriggeredAt = freezed,}) {
  return _then(_self.copyWith(
alertId: null == alertId ? _self.alertId : alertId // ignore: cast_nullable_to_non_nullable
as String,vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,busName: null == busName ? _self.busName : busName // ignore: cast_nullable_to_non_nullable
as String,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastTriggeredAt: freezed == lastTriggeredAt ? _self.lastTriggeredAt : lastTriggeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertEntity].
extension AlertEntityPatterns on AlertEntity {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertEntity() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertEntity value)  $default,){
final _that = this;
switch (_that) {
case _AlertEntity():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertEntity value)?  $default,){
final _that = this;
switch (_that) {
case _AlertEntity() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String alertId,  String vehicleId,  String busName,  double radiusKm,  bool isActive,  DateTime createdAt,  DateTime? lastTriggeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertEntity() when $default != null:
return $default(_that.alertId,_that.vehicleId,_that.busName,_that.radiusKm,_that.isActive,_that.createdAt,_that.lastTriggeredAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String alertId,  String vehicleId,  String busName,  double radiusKm,  bool isActive,  DateTime createdAt,  DateTime? lastTriggeredAt)  $default,) {final _that = this;
switch (_that) {
case _AlertEntity():
return $default(_that.alertId,_that.vehicleId,_that.busName,_that.radiusKm,_that.isActive,_that.createdAt,_that.lastTriggeredAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String alertId,  String vehicleId,  String busName,  double radiusKm,  bool isActive,  DateTime createdAt,  DateTime? lastTriggeredAt)?  $default,) {final _that = this;
switch (_that) {
case _AlertEntity() when $default != null:
return $default(_that.alertId,_that.vehicleId,_that.busName,_that.radiusKm,_that.isActive,_that.createdAt,_that.lastTriggeredAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AlertEntity implements AlertEntity {
  const _AlertEntity({required this.alertId, required this.vehicleId, required this.busName, required this.radiusKm, this.isActive = true, required this.createdAt, this.lastTriggeredAt});
  factory _AlertEntity.fromJson(Map<String, dynamic> json) => _$AlertEntityFromJson(json);

@override final  String alertId;
@override final  String vehicleId;
@override final  String busName;
@override final  double radiusKm;
@override@JsonKey() final  bool isActive;
@override final  DateTime createdAt;
@override final  DateTime? lastTriggeredAt;

/// Create a copy of AlertEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertEntityCopyWith<_AlertEntity> get copyWith => __$AlertEntityCopyWithImpl<_AlertEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlertEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertEntity&&(identical(other.alertId, alertId) || other.alertId == alertId)&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.busName, busName) || other.busName == busName)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastTriggeredAt, lastTriggeredAt) || other.lastTriggeredAt == lastTriggeredAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,alertId,vehicleId,busName,radiusKm,isActive,createdAt,lastTriggeredAt);

@override
String toString() {
  return 'AlertEntity(alertId: $alertId, vehicleId: $vehicleId, busName: $busName, radiusKm: $radiusKm, isActive: $isActive, createdAt: $createdAt, lastTriggeredAt: $lastTriggeredAt)';
}


}

/// @nodoc
abstract mixin class _$AlertEntityCopyWith<$Res> implements $AlertEntityCopyWith<$Res> {
  factory _$AlertEntityCopyWith(_AlertEntity value, $Res Function(_AlertEntity) _then) = __$AlertEntityCopyWithImpl;
@override @useResult
$Res call({
 String alertId, String vehicleId, String busName, double radiusKm, bool isActive, DateTime createdAt, DateTime? lastTriggeredAt
});




}
/// @nodoc
class __$AlertEntityCopyWithImpl<$Res>
    implements _$AlertEntityCopyWith<$Res> {
  __$AlertEntityCopyWithImpl(this._self, this._then);

  final _AlertEntity _self;
  final $Res Function(_AlertEntity) _then;

/// Create a copy of AlertEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alertId = null,Object? vehicleId = null,Object? busName = null,Object? radiusKm = null,Object? isActive = null,Object? createdAt = null,Object? lastTriggeredAt = freezed,}) {
  return _then(_AlertEntity(
alertId: null == alertId ? _self.alertId : alertId // ignore: cast_nullable_to_non_nullable
as String,vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,busName: null == busName ? _self.busName : busName // ignore: cast_nullable_to_non_nullable
as String,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastTriggeredAt: freezed == lastTriggeredAt ? _self.lastTriggeredAt : lastTriggeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
