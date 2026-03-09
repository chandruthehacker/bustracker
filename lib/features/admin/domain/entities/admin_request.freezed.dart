// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminRequest {

 String get requestId; String get driverUid; String get driverEmail; String? get driverName; String? get licenseNumber;// Vehicle info submitted with the request
 String? get busName; String? get busNumber; String? get busType; int? get seatCapacity; String get status;// pending | approved | rejected
 DateTime get requestedAt; DateTime? get reviewedAt; String? get reviewedBy; String? get rejectionReason;
/// Create a copy of AdminRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminRequestCopyWith<AdminRequest> get copyWith => _$AdminRequestCopyWithImpl<AdminRequest>(this as AdminRequest, _$identity);

  /// Serializes this AdminRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminRequest&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.driverUid, driverUid) || other.driverUid == driverUid)&&(identical(other.driverEmail, driverEmail) || other.driverEmail == driverEmail)&&(identical(other.driverName, driverName) || other.driverName == driverName)&&(identical(other.licenseNumber, licenseNumber) || other.licenseNumber == licenseNumber)&&(identical(other.busName, busName) || other.busName == busName)&&(identical(other.busNumber, busNumber) || other.busNumber == busNumber)&&(identical(other.busType, busType) || other.busType == busType)&&(identical(other.seatCapacity, seatCapacity) || other.seatCapacity == seatCapacity)&&(identical(other.status, status) || other.status == status)&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.reviewedBy, reviewedBy) || other.reviewedBy == reviewedBy)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,driverUid,driverEmail,driverName,licenseNumber,busName,busNumber,busType,seatCapacity,status,requestedAt,reviewedAt,reviewedBy,rejectionReason);

@override
String toString() {
  return 'AdminRequest(requestId: $requestId, driverUid: $driverUid, driverEmail: $driverEmail, driverName: $driverName, licenseNumber: $licenseNumber, busName: $busName, busNumber: $busNumber, busType: $busType, seatCapacity: $seatCapacity, status: $status, requestedAt: $requestedAt, reviewedAt: $reviewedAt, reviewedBy: $reviewedBy, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class $AdminRequestCopyWith<$Res>  {
  factory $AdminRequestCopyWith(AdminRequest value, $Res Function(AdminRequest) _then) = _$AdminRequestCopyWithImpl;
@useResult
$Res call({
 String requestId, String driverUid, String driverEmail, String? driverName, String? licenseNumber, String? busName, String? busNumber, String? busType, int? seatCapacity, String status, DateTime requestedAt, DateTime? reviewedAt, String? reviewedBy, String? rejectionReason
});




}
/// @nodoc
class _$AdminRequestCopyWithImpl<$Res>
    implements $AdminRequestCopyWith<$Res> {
  _$AdminRequestCopyWithImpl(this._self, this._then);

  final AdminRequest _self;
  final $Res Function(AdminRequest) _then;

/// Create a copy of AdminRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? driverUid = null,Object? driverEmail = null,Object? driverName = freezed,Object? licenseNumber = freezed,Object? busName = freezed,Object? busNumber = freezed,Object? busType = freezed,Object? seatCapacity = freezed,Object? status = null,Object? requestedAt = null,Object? reviewedAt = freezed,Object? reviewedBy = freezed,Object? rejectionReason = freezed,}) {
  return _then(_self.copyWith(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,driverUid: null == driverUid ? _self.driverUid : driverUid // ignore: cast_nullable_to_non_nullable
as String,driverEmail: null == driverEmail ? _self.driverEmail : driverEmail // ignore: cast_nullable_to_non_nullable
as String,driverName: freezed == driverName ? _self.driverName : driverName // ignore: cast_nullable_to_non_nullable
as String?,licenseNumber: freezed == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String?,busName: freezed == busName ? _self.busName : busName // ignore: cast_nullable_to_non_nullable
as String?,busNumber: freezed == busNumber ? _self.busNumber : busNumber // ignore: cast_nullable_to_non_nullable
as String?,busType: freezed == busType ? _self.busType : busType // ignore: cast_nullable_to_non_nullable
as String?,seatCapacity: freezed == seatCapacity ? _self.seatCapacity : seatCapacity // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminRequest].
extension AdminRequestPatterns on AdminRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminRequest value)  $default,){
final _that = this;
switch (_that) {
case _AdminRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AdminRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String requestId,  String driverUid,  String driverEmail,  String? driverName,  String? licenseNumber,  String? busName,  String? busNumber,  String? busType,  int? seatCapacity,  String status,  DateTime requestedAt,  DateTime? reviewedAt,  String? reviewedBy,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminRequest() when $default != null:
return $default(_that.requestId,_that.driverUid,_that.driverEmail,_that.driverName,_that.licenseNumber,_that.busName,_that.busNumber,_that.busType,_that.seatCapacity,_that.status,_that.requestedAt,_that.reviewedAt,_that.reviewedBy,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String requestId,  String driverUid,  String driverEmail,  String? driverName,  String? licenseNumber,  String? busName,  String? busNumber,  String? busType,  int? seatCapacity,  String status,  DateTime requestedAt,  DateTime? reviewedAt,  String? reviewedBy,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _AdminRequest():
return $default(_that.requestId,_that.driverUid,_that.driverEmail,_that.driverName,_that.licenseNumber,_that.busName,_that.busNumber,_that.busType,_that.seatCapacity,_that.status,_that.requestedAt,_that.reviewedAt,_that.reviewedBy,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String requestId,  String driverUid,  String driverEmail,  String? driverName,  String? licenseNumber,  String? busName,  String? busNumber,  String? busType,  int? seatCapacity,  String status,  DateTime requestedAt,  DateTime? reviewedAt,  String? reviewedBy,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _AdminRequest() when $default != null:
return $default(_that.requestId,_that.driverUid,_that.driverEmail,_that.driverName,_that.licenseNumber,_that.busName,_that.busNumber,_that.busType,_that.seatCapacity,_that.status,_that.requestedAt,_that.reviewedAt,_that.reviewedBy,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminRequest implements AdminRequest {
  const _AdminRequest({required this.requestId, required this.driverUid, required this.driverEmail, this.driverName, this.licenseNumber, this.busName, this.busNumber, this.busType, this.seatCapacity, this.status = 'pending', required this.requestedAt, this.reviewedAt, this.reviewedBy, this.rejectionReason});
  factory _AdminRequest.fromJson(Map<String, dynamic> json) => _$AdminRequestFromJson(json);

@override final  String requestId;
@override final  String driverUid;
@override final  String driverEmail;
@override final  String? driverName;
@override final  String? licenseNumber;
// Vehicle info submitted with the request
@override final  String? busName;
@override final  String? busNumber;
@override final  String? busType;
@override final  int? seatCapacity;
@override@JsonKey() final  String status;
// pending | approved | rejected
@override final  DateTime requestedAt;
@override final  DateTime? reviewedAt;
@override final  String? reviewedBy;
@override final  String? rejectionReason;

/// Create a copy of AdminRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminRequestCopyWith<_AdminRequest> get copyWith => __$AdminRequestCopyWithImpl<_AdminRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminRequest&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.driverUid, driverUid) || other.driverUid == driverUid)&&(identical(other.driverEmail, driverEmail) || other.driverEmail == driverEmail)&&(identical(other.driverName, driverName) || other.driverName == driverName)&&(identical(other.licenseNumber, licenseNumber) || other.licenseNumber == licenseNumber)&&(identical(other.busName, busName) || other.busName == busName)&&(identical(other.busNumber, busNumber) || other.busNumber == busNumber)&&(identical(other.busType, busType) || other.busType == busType)&&(identical(other.seatCapacity, seatCapacity) || other.seatCapacity == seatCapacity)&&(identical(other.status, status) || other.status == status)&&(identical(other.requestedAt, requestedAt) || other.requestedAt == requestedAt)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt)&&(identical(other.reviewedBy, reviewedBy) || other.reviewedBy == reviewedBy)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestId,driverUid,driverEmail,driverName,licenseNumber,busName,busNumber,busType,seatCapacity,status,requestedAt,reviewedAt,reviewedBy,rejectionReason);

@override
String toString() {
  return 'AdminRequest(requestId: $requestId, driverUid: $driverUid, driverEmail: $driverEmail, driverName: $driverName, licenseNumber: $licenseNumber, busName: $busName, busNumber: $busNumber, busType: $busType, seatCapacity: $seatCapacity, status: $status, requestedAt: $requestedAt, reviewedAt: $reviewedAt, reviewedBy: $reviewedBy, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$AdminRequestCopyWith<$Res> implements $AdminRequestCopyWith<$Res> {
  factory _$AdminRequestCopyWith(_AdminRequest value, $Res Function(_AdminRequest) _then) = __$AdminRequestCopyWithImpl;
@override @useResult
$Res call({
 String requestId, String driverUid, String driverEmail, String? driverName, String? licenseNumber, String? busName, String? busNumber, String? busType, int? seatCapacity, String status, DateTime requestedAt, DateTime? reviewedAt, String? reviewedBy, String? rejectionReason
});




}
/// @nodoc
class __$AdminRequestCopyWithImpl<$Res>
    implements _$AdminRequestCopyWith<$Res> {
  __$AdminRequestCopyWithImpl(this._self, this._then);

  final _AdminRequest _self;
  final $Res Function(_AdminRequest) _then;

/// Create a copy of AdminRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? driverUid = null,Object? driverEmail = null,Object? driverName = freezed,Object? licenseNumber = freezed,Object? busName = freezed,Object? busNumber = freezed,Object? busType = freezed,Object? seatCapacity = freezed,Object? status = null,Object? requestedAt = null,Object? reviewedAt = freezed,Object? reviewedBy = freezed,Object? rejectionReason = freezed,}) {
  return _then(_AdminRequest(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,driverUid: null == driverUid ? _self.driverUid : driverUid // ignore: cast_nullable_to_non_nullable
as String,driverEmail: null == driverEmail ? _self.driverEmail : driverEmail // ignore: cast_nullable_to_non_nullable
as String,driverName: freezed == driverName ? _self.driverName : driverName // ignore: cast_nullable_to_non_nullable
as String?,licenseNumber: freezed == licenseNumber ? _self.licenseNumber : licenseNumber // ignore: cast_nullable_to_non_nullable
as String?,busName: freezed == busName ? _self.busName : busName // ignore: cast_nullable_to_non_nullable
as String?,busNumber: freezed == busNumber ? _self.busNumber : busNumber // ignore: cast_nullable_to_non_nullable
as String?,busType: freezed == busType ? _self.busType : busType // ignore: cast_nullable_to_non_nullable
as String?,seatCapacity: freezed == seatCapacity ? _self.seatCapacity : seatCapacity // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,requestedAt: null == requestedAt ? _self.requestedAt : requestedAt // ignore: cast_nullable_to_non_nullable
as DateTime,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reviewedBy: freezed == reviewedBy ? _self.reviewedBy : reviewedBy // ignore: cast_nullable_to_non_nullable
as String?,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
