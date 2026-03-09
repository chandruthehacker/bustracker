// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vehicle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VehicleEntity {

 String get vehicleId; String get busName; String get busNumber; String get busType; int get seatCapacity; String get driverId; bool get isActive; LocationPoint? get location; String? get geohash; String? get currentTripId; String? get currentRouteId;// Location hierarchy for search
 String? get state; String? get district; String? get city;
/// Create a copy of VehicleEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VehicleEntityCopyWith<VehicleEntity> get copyWith => _$VehicleEntityCopyWithImpl<VehicleEntity>(this as VehicleEntity, _$identity);

  /// Serializes this VehicleEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VehicleEntity&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.busName, busName) || other.busName == busName)&&(identical(other.busNumber, busNumber) || other.busNumber == busNumber)&&(identical(other.busType, busType) || other.busType == busType)&&(identical(other.seatCapacity, seatCapacity) || other.seatCapacity == seatCapacity)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.location, location) || other.location == location)&&(identical(other.geohash, geohash) || other.geohash == geohash)&&(identical(other.currentTripId, currentTripId) || other.currentTripId == currentTripId)&&(identical(other.currentRouteId, currentRouteId) || other.currentRouteId == currentRouteId)&&(identical(other.state, state) || other.state == state)&&(identical(other.district, district) || other.district == district)&&(identical(other.city, city) || other.city == city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,vehicleId,busName,busNumber,busType,seatCapacity,driverId,isActive,location,geohash,currentTripId,currentRouteId,state,district,city);

@override
String toString() {
  return 'VehicleEntity(vehicleId: $vehicleId, busName: $busName, busNumber: $busNumber, busType: $busType, seatCapacity: $seatCapacity, driverId: $driverId, isActive: $isActive, location: $location, geohash: $geohash, currentTripId: $currentTripId, currentRouteId: $currentRouteId, state: $state, district: $district, city: $city)';
}


}

/// @nodoc
abstract mixin class $VehicleEntityCopyWith<$Res>  {
  factory $VehicleEntityCopyWith(VehicleEntity value, $Res Function(VehicleEntity) _then) = _$VehicleEntityCopyWithImpl;
@useResult
$Res call({
 String vehicleId, String busName, String busNumber, String busType, int seatCapacity, String driverId, bool isActive, LocationPoint? location, String? geohash, String? currentTripId, String? currentRouteId, String? state, String? district, String? city
});


$LocationPointCopyWith<$Res>? get location;

}
/// @nodoc
class _$VehicleEntityCopyWithImpl<$Res>
    implements $VehicleEntityCopyWith<$Res> {
  _$VehicleEntityCopyWithImpl(this._self, this._then);

  final VehicleEntity _self;
  final $Res Function(VehicleEntity) _then;

/// Create a copy of VehicleEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vehicleId = null,Object? busName = null,Object? busNumber = null,Object? busType = null,Object? seatCapacity = null,Object? driverId = null,Object? isActive = null,Object? location = freezed,Object? geohash = freezed,Object? currentTripId = freezed,Object? currentRouteId = freezed,Object? state = freezed,Object? district = freezed,Object? city = freezed,}) {
  return _then(_self.copyWith(
vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,busName: null == busName ? _self.busName : busName // ignore: cast_nullable_to_non_nullable
as String,busNumber: null == busNumber ? _self.busNumber : busNumber // ignore: cast_nullable_to_non_nullable
as String,busType: null == busType ? _self.busType : busType // ignore: cast_nullable_to_non_nullable
as String,seatCapacity: null == seatCapacity ? _self.seatCapacity : seatCapacity // ignore: cast_nullable_to_non_nullable
as int,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as LocationPoint?,geohash: freezed == geohash ? _self.geohash : geohash // ignore: cast_nullable_to_non_nullable
as String?,currentTripId: freezed == currentTripId ? _self.currentTripId : currentTripId // ignore: cast_nullable_to_non_nullable
as String?,currentRouteId: freezed == currentRouteId ? _self.currentRouteId : currentRouteId // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of VehicleEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationPointCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $LocationPointCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [VehicleEntity].
extension VehicleEntityPatterns on VehicleEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VehicleEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VehicleEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VehicleEntity value)  $default,){
final _that = this;
switch (_that) {
case _VehicleEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VehicleEntity value)?  $default,){
final _that = this;
switch (_that) {
case _VehicleEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String vehicleId,  String busName,  String busNumber,  String busType,  int seatCapacity,  String driverId,  bool isActive,  LocationPoint? location,  String? geohash,  String? currentTripId,  String? currentRouteId,  String? state,  String? district,  String? city)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VehicleEntity() when $default != null:
return $default(_that.vehicleId,_that.busName,_that.busNumber,_that.busType,_that.seatCapacity,_that.driverId,_that.isActive,_that.location,_that.geohash,_that.currentTripId,_that.currentRouteId,_that.state,_that.district,_that.city);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String vehicleId,  String busName,  String busNumber,  String busType,  int seatCapacity,  String driverId,  bool isActive,  LocationPoint? location,  String? geohash,  String? currentTripId,  String? currentRouteId,  String? state,  String? district,  String? city)  $default,) {final _that = this;
switch (_that) {
case _VehicleEntity():
return $default(_that.vehicleId,_that.busName,_that.busNumber,_that.busType,_that.seatCapacity,_that.driverId,_that.isActive,_that.location,_that.geohash,_that.currentTripId,_that.currentRouteId,_that.state,_that.district,_that.city);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String vehicleId,  String busName,  String busNumber,  String busType,  int seatCapacity,  String driverId,  bool isActive,  LocationPoint? location,  String? geohash,  String? currentTripId,  String? currentRouteId,  String? state,  String? district,  String? city)?  $default,) {final _that = this;
switch (_that) {
case _VehicleEntity() when $default != null:
return $default(_that.vehicleId,_that.busName,_that.busNumber,_that.busType,_that.seatCapacity,_that.driverId,_that.isActive,_that.location,_that.geohash,_that.currentTripId,_that.currentRouteId,_that.state,_that.district,_that.city);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VehicleEntity implements VehicleEntity {
  const _VehicleEntity({required this.vehicleId, required this.busName, required this.busNumber, required this.busType, required this.seatCapacity, required this.driverId, this.isActive = true, this.location, this.geohash, this.currentTripId, this.currentRouteId, this.state, this.district, this.city});
  factory _VehicleEntity.fromJson(Map<String, dynamic> json) => _$VehicleEntityFromJson(json);

@override final  String vehicleId;
@override final  String busName;
@override final  String busNumber;
@override final  String busType;
@override final  int seatCapacity;
@override final  String driverId;
@override@JsonKey() final  bool isActive;
@override final  LocationPoint? location;
@override final  String? geohash;
@override final  String? currentTripId;
@override final  String? currentRouteId;
// Location hierarchy for search
@override final  String? state;
@override final  String? district;
@override final  String? city;

/// Create a copy of VehicleEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VehicleEntityCopyWith<_VehicleEntity> get copyWith => __$VehicleEntityCopyWithImpl<_VehicleEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VehicleEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VehicleEntity&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.busName, busName) || other.busName == busName)&&(identical(other.busNumber, busNumber) || other.busNumber == busNumber)&&(identical(other.busType, busType) || other.busType == busType)&&(identical(other.seatCapacity, seatCapacity) || other.seatCapacity == seatCapacity)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.location, location) || other.location == location)&&(identical(other.geohash, geohash) || other.geohash == geohash)&&(identical(other.currentTripId, currentTripId) || other.currentTripId == currentTripId)&&(identical(other.currentRouteId, currentRouteId) || other.currentRouteId == currentRouteId)&&(identical(other.state, state) || other.state == state)&&(identical(other.district, district) || other.district == district)&&(identical(other.city, city) || other.city == city));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,vehicleId,busName,busNumber,busType,seatCapacity,driverId,isActive,location,geohash,currentTripId,currentRouteId,state,district,city);

@override
String toString() {
  return 'VehicleEntity(vehicleId: $vehicleId, busName: $busName, busNumber: $busNumber, busType: $busType, seatCapacity: $seatCapacity, driverId: $driverId, isActive: $isActive, location: $location, geohash: $geohash, currentTripId: $currentTripId, currentRouteId: $currentRouteId, state: $state, district: $district, city: $city)';
}


}

/// @nodoc
abstract mixin class _$VehicleEntityCopyWith<$Res> implements $VehicleEntityCopyWith<$Res> {
  factory _$VehicleEntityCopyWith(_VehicleEntity value, $Res Function(_VehicleEntity) _then) = __$VehicleEntityCopyWithImpl;
@override @useResult
$Res call({
 String vehicleId, String busName, String busNumber, String busType, int seatCapacity, String driverId, bool isActive, LocationPoint? location, String? geohash, String? currentTripId, String? currentRouteId, String? state, String? district, String? city
});


@override $LocationPointCopyWith<$Res>? get location;

}
/// @nodoc
class __$VehicleEntityCopyWithImpl<$Res>
    implements _$VehicleEntityCopyWith<$Res> {
  __$VehicleEntityCopyWithImpl(this._self, this._then);

  final _VehicleEntity _self;
  final $Res Function(_VehicleEntity) _then;

/// Create a copy of VehicleEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vehicleId = null,Object? busName = null,Object? busNumber = null,Object? busType = null,Object? seatCapacity = null,Object? driverId = null,Object? isActive = null,Object? location = freezed,Object? geohash = freezed,Object? currentTripId = freezed,Object? currentRouteId = freezed,Object? state = freezed,Object? district = freezed,Object? city = freezed,}) {
  return _then(_VehicleEntity(
vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,busName: null == busName ? _self.busName : busName // ignore: cast_nullable_to_non_nullable
as String,busNumber: null == busNumber ? _self.busNumber : busNumber // ignore: cast_nullable_to_non_nullable
as String,busType: null == busType ? _self.busType : busType // ignore: cast_nullable_to_non_nullable
as String,seatCapacity: null == seatCapacity ? _self.seatCapacity : seatCapacity // ignore: cast_nullable_to_non_nullable
as int,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as LocationPoint?,geohash: freezed == geohash ? _self.geohash : geohash // ignore: cast_nullable_to_non_nullable
as String?,currentTripId: freezed == currentTripId ? _self.currentTripId : currentTripId // ignore: cast_nullable_to_non_nullable
as String?,currentRouteId: freezed == currentRouteId ? _self.currentRouteId : currentRouteId // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,district: freezed == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of VehicleEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationPointCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $LocationPointCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}

// dart format on
