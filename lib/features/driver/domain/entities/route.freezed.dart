// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RouteEntity {

 String get routeId; String get vehicleId; String get driverId; String get name; LocationPoint get startLocation; List<LocationPoint> get stops; LocationPoint get endLocation; String get encodedPolyline; int get distanceMeters; int get durationSeconds;
/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RouteEntityCopyWith<RouteEntity> get copyWith => _$RouteEntityCopyWithImpl<RouteEntity>(this as RouteEntity, _$identity);

  /// Serializes this RouteEntity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RouteEntity&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&(identical(other.name, name) || other.name == name)&&(identical(other.startLocation, startLocation) || other.startLocation == startLocation)&&const DeepCollectionEquality().equals(other.stops, stops)&&(identical(other.endLocation, endLocation) || other.endLocation == endLocation)&&(identical(other.encodedPolyline, encodedPolyline) || other.encodedPolyline == encodedPolyline)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,routeId,vehicleId,driverId,name,startLocation,const DeepCollectionEquality().hash(stops),endLocation,encodedPolyline,distanceMeters,durationSeconds);

@override
String toString() {
  return 'RouteEntity(routeId: $routeId, vehicleId: $vehicleId, driverId: $driverId, name: $name, startLocation: $startLocation, stops: $stops, endLocation: $endLocation, encodedPolyline: $encodedPolyline, distanceMeters: $distanceMeters, durationSeconds: $durationSeconds)';
}


}

/// @nodoc
abstract mixin class $RouteEntityCopyWith<$Res>  {
  factory $RouteEntityCopyWith(RouteEntity value, $Res Function(RouteEntity) _then) = _$RouteEntityCopyWithImpl;
@useResult
$Res call({
 String routeId, String vehicleId, String driverId, String name, LocationPoint startLocation, List<LocationPoint> stops, LocationPoint endLocation, String encodedPolyline, int distanceMeters, int durationSeconds
});


$LocationPointCopyWith<$Res> get startLocation;$LocationPointCopyWith<$Res> get endLocation;

}
/// @nodoc
class _$RouteEntityCopyWithImpl<$Res>
    implements $RouteEntityCopyWith<$Res> {
  _$RouteEntityCopyWithImpl(this._self, this._then);

  final RouteEntity _self;
  final $Res Function(RouteEntity) _then;

/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? routeId = null,Object? vehicleId = null,Object? driverId = null,Object? name = null,Object? startLocation = null,Object? stops = null,Object? endLocation = null,Object? encodedPolyline = null,Object? distanceMeters = null,Object? durationSeconds = null,}) {
  return _then(_self.copyWith(
routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startLocation: null == startLocation ? _self.startLocation : startLocation // ignore: cast_nullable_to_non_nullable
as LocationPoint,stops: null == stops ? _self.stops : stops // ignore: cast_nullable_to_non_nullable
as List<LocationPoint>,endLocation: null == endLocation ? _self.endLocation : endLocation // ignore: cast_nullable_to_non_nullable
as LocationPoint,encodedPolyline: null == encodedPolyline ? _self.encodedPolyline : encodedPolyline // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationPointCopyWith<$Res> get startLocation {
  
  return $LocationPointCopyWith<$Res>(_self.startLocation, (value) {
    return _then(_self.copyWith(startLocation: value));
  });
}/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationPointCopyWith<$Res> get endLocation {
  
  return $LocationPointCopyWith<$Res>(_self.endLocation, (value) {
    return _then(_self.copyWith(endLocation: value));
  });
}
}


/// Adds pattern-matching-related methods to [RouteEntity].
extension RouteEntityPatterns on RouteEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RouteEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RouteEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RouteEntity value)  $default,){
final _that = this;
switch (_that) {
case _RouteEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RouteEntity value)?  $default,){
final _that = this;
switch (_that) {
case _RouteEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String routeId,  String vehicleId,  String driverId,  String name,  LocationPoint startLocation,  List<LocationPoint> stops,  LocationPoint endLocation,  String encodedPolyline,  int distanceMeters,  int durationSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RouteEntity() when $default != null:
return $default(_that.routeId,_that.vehicleId,_that.driverId,_that.name,_that.startLocation,_that.stops,_that.endLocation,_that.encodedPolyline,_that.distanceMeters,_that.durationSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String routeId,  String vehicleId,  String driverId,  String name,  LocationPoint startLocation,  List<LocationPoint> stops,  LocationPoint endLocation,  String encodedPolyline,  int distanceMeters,  int durationSeconds)  $default,) {final _that = this;
switch (_that) {
case _RouteEntity():
return $default(_that.routeId,_that.vehicleId,_that.driverId,_that.name,_that.startLocation,_that.stops,_that.endLocation,_that.encodedPolyline,_that.distanceMeters,_that.durationSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String routeId,  String vehicleId,  String driverId,  String name,  LocationPoint startLocation,  List<LocationPoint> stops,  LocationPoint endLocation,  String encodedPolyline,  int distanceMeters,  int durationSeconds)?  $default,) {final _that = this;
switch (_that) {
case _RouteEntity() when $default != null:
return $default(_that.routeId,_that.vehicleId,_that.driverId,_that.name,_that.startLocation,_that.stops,_that.endLocation,_that.encodedPolyline,_that.distanceMeters,_that.durationSeconds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RouteEntity implements RouteEntity {
  const _RouteEntity({required this.routeId, required this.vehicleId, required this.driverId, required this.name, required this.startLocation, required final  List<LocationPoint> stops, required this.endLocation, required this.encodedPolyline, required this.distanceMeters, required this.durationSeconds}): _stops = stops;
  factory _RouteEntity.fromJson(Map<String, dynamic> json) => _$RouteEntityFromJson(json);

@override final  String routeId;
@override final  String vehicleId;
@override final  String driverId;
@override final  String name;
@override final  LocationPoint startLocation;
 final  List<LocationPoint> _stops;
@override List<LocationPoint> get stops {
  if (_stops is EqualUnmodifiableListView) return _stops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stops);
}

@override final  LocationPoint endLocation;
@override final  String encodedPolyline;
@override final  int distanceMeters;
@override final  int durationSeconds;

/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RouteEntityCopyWith<_RouteEntity> get copyWith => __$RouteEntityCopyWithImpl<_RouteEntity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RouteEntityToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RouteEntity&&(identical(other.routeId, routeId) || other.routeId == routeId)&&(identical(other.vehicleId, vehicleId) || other.vehicleId == vehicleId)&&(identical(other.driverId, driverId) || other.driverId == driverId)&&(identical(other.name, name) || other.name == name)&&(identical(other.startLocation, startLocation) || other.startLocation == startLocation)&&const DeepCollectionEquality().equals(other._stops, _stops)&&(identical(other.endLocation, endLocation) || other.endLocation == endLocation)&&(identical(other.encodedPolyline, encodedPolyline) || other.encodedPolyline == encodedPolyline)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,routeId,vehicleId,driverId,name,startLocation,const DeepCollectionEquality().hash(_stops),endLocation,encodedPolyline,distanceMeters,durationSeconds);

@override
String toString() {
  return 'RouteEntity(routeId: $routeId, vehicleId: $vehicleId, driverId: $driverId, name: $name, startLocation: $startLocation, stops: $stops, endLocation: $endLocation, encodedPolyline: $encodedPolyline, distanceMeters: $distanceMeters, durationSeconds: $durationSeconds)';
}


}

/// @nodoc
abstract mixin class _$RouteEntityCopyWith<$Res> implements $RouteEntityCopyWith<$Res> {
  factory _$RouteEntityCopyWith(_RouteEntity value, $Res Function(_RouteEntity) _then) = __$RouteEntityCopyWithImpl;
@override @useResult
$Res call({
 String routeId, String vehicleId, String driverId, String name, LocationPoint startLocation, List<LocationPoint> stops, LocationPoint endLocation, String encodedPolyline, int distanceMeters, int durationSeconds
});


@override $LocationPointCopyWith<$Res> get startLocation;@override $LocationPointCopyWith<$Res> get endLocation;

}
/// @nodoc
class __$RouteEntityCopyWithImpl<$Res>
    implements _$RouteEntityCopyWith<$Res> {
  __$RouteEntityCopyWithImpl(this._self, this._then);

  final _RouteEntity _self;
  final $Res Function(_RouteEntity) _then;

/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? routeId = null,Object? vehicleId = null,Object? driverId = null,Object? name = null,Object? startLocation = null,Object? stops = null,Object? endLocation = null,Object? encodedPolyline = null,Object? distanceMeters = null,Object? durationSeconds = null,}) {
  return _then(_RouteEntity(
routeId: null == routeId ? _self.routeId : routeId // ignore: cast_nullable_to_non_nullable
as String,vehicleId: null == vehicleId ? _self.vehicleId : vehicleId // ignore: cast_nullable_to_non_nullable
as String,driverId: null == driverId ? _self.driverId : driverId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,startLocation: null == startLocation ? _self.startLocation : startLocation // ignore: cast_nullable_to_non_nullable
as LocationPoint,stops: null == stops ? _self._stops : stops // ignore: cast_nullable_to_non_nullable
as List<LocationPoint>,endLocation: null == endLocation ? _self.endLocation : endLocation // ignore: cast_nullable_to_non_nullable
as LocationPoint,encodedPolyline: null == encodedPolyline ? _self.encodedPolyline : encodedPolyline // ignore: cast_nullable_to_non_nullable
as String,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationPointCopyWith<$Res> get startLocation {
  
  return $LocationPointCopyWith<$Res>(_self.startLocation, (value) {
    return _then(_self.copyWith(startLocation: value));
  });
}/// Create a copy of RouteEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LocationPointCopyWith<$Res> get endLocation {
  
  return $LocationPointCopyWith<$Res>(_self.endLocation, (value) {
    return _then(_self.copyWith(endLocation: value));
  });
}
}

// dart format on
