// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upload_job.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadJob {

 String get jobId; String get filename; String get status; int? get totalRows; int get processedRows; int get skippedRows; int get progress; String? get errorMessage; String? get completedAt;
/// Create a copy of UploadJob
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadJobCopyWith<UploadJob> get copyWith => _$UploadJobCopyWithImpl<UploadJob>(this as UploadJob, _$identity);

  /// Serializes this UploadJob to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadJob&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalRows, totalRows) || other.totalRows == totalRows)&&(identical(other.processedRows, processedRows) || other.processedRows == processedRows)&&(identical(other.skippedRows, skippedRows) || other.skippedRows == skippedRows)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,jobId,filename,status,totalRows,processedRows,skippedRows,progress,errorMessage,completedAt);

@override
String toString() {
  return 'UploadJob(jobId: $jobId, filename: $filename, status: $status, totalRows: $totalRows, processedRows: $processedRows, skippedRows: $skippedRows, progress: $progress, errorMessage: $errorMessage, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class $UploadJobCopyWith<$Res>  {
  factory $UploadJobCopyWith(UploadJob value, $Res Function(UploadJob) _then) = _$UploadJobCopyWithImpl;
@useResult
$Res call({
 String jobId, String filename, String status, int? totalRows, int processedRows, int skippedRows, int progress, String? errorMessage, String? completedAt
});




}
/// @nodoc
class _$UploadJobCopyWithImpl<$Res>
    implements $UploadJobCopyWith<$Res> {
  _$UploadJobCopyWithImpl(this._self, this._then);

  final UploadJob _self;
  final $Res Function(UploadJob) _then;

/// Create a copy of UploadJob
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jobId = null,Object? filename = null,Object? status = null,Object? totalRows = freezed,Object? processedRows = null,Object? skippedRows = null,Object? progress = null,Object? errorMessage = freezed,Object? completedAt = freezed,}) {
  return _then(_self.copyWith(
jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,totalRows: freezed == totalRows ? _self.totalRows : totalRows // ignore: cast_nullable_to_non_nullable
as int?,processedRows: null == processedRows ? _self.processedRows : processedRows // ignore: cast_nullable_to_non_nullable
as int,skippedRows: null == skippedRows ? _self.skippedRows : skippedRows // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadJob].
extension UploadJobPatterns on UploadJob {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadJob value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadJob() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadJob value)  $default,){
final _that = this;
switch (_that) {
case _UploadJob():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadJob value)?  $default,){
final _that = this;
switch (_that) {
case _UploadJob() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String jobId,  String filename,  String status,  int? totalRows,  int processedRows,  int skippedRows,  int progress,  String? errorMessage,  String? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadJob() when $default != null:
return $default(_that.jobId,_that.filename,_that.status,_that.totalRows,_that.processedRows,_that.skippedRows,_that.progress,_that.errorMessage,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String jobId,  String filename,  String status,  int? totalRows,  int processedRows,  int skippedRows,  int progress,  String? errorMessage,  String? completedAt)  $default,) {final _that = this;
switch (_that) {
case _UploadJob():
return $default(_that.jobId,_that.filename,_that.status,_that.totalRows,_that.processedRows,_that.skippedRows,_that.progress,_that.errorMessage,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String jobId,  String filename,  String status,  int? totalRows,  int processedRows,  int skippedRows,  int progress,  String? errorMessage,  String? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _UploadJob() when $default != null:
return $default(_that.jobId,_that.filename,_that.status,_that.totalRows,_that.processedRows,_that.skippedRows,_that.progress,_that.errorMessage,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UploadJob implements UploadJob {
  const _UploadJob({required this.jobId, required this.filename, required this.status, this.totalRows, this.processedRows = 0, this.skippedRows = 0, this.progress = 0, this.errorMessage, this.completedAt});
  factory _UploadJob.fromJson(Map<String, dynamic> json) => _$UploadJobFromJson(json);

@override final  String jobId;
@override final  String filename;
@override final  String status;
@override final  int? totalRows;
@override@JsonKey() final  int processedRows;
@override@JsonKey() final  int skippedRows;
@override@JsonKey() final  int progress;
@override final  String? errorMessage;
@override final  String? completedAt;

/// Create a copy of UploadJob
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadJobCopyWith<_UploadJob> get copyWith => __$UploadJobCopyWithImpl<_UploadJob>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UploadJobToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadJob&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.filename, filename) || other.filename == filename)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalRows, totalRows) || other.totalRows == totalRows)&&(identical(other.processedRows, processedRows) || other.processedRows == processedRows)&&(identical(other.skippedRows, skippedRows) || other.skippedRows == skippedRows)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,jobId,filename,status,totalRows,processedRows,skippedRows,progress,errorMessage,completedAt);

@override
String toString() {
  return 'UploadJob(jobId: $jobId, filename: $filename, status: $status, totalRows: $totalRows, processedRows: $processedRows, skippedRows: $skippedRows, progress: $progress, errorMessage: $errorMessage, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$UploadJobCopyWith<$Res> implements $UploadJobCopyWith<$Res> {
  factory _$UploadJobCopyWith(_UploadJob value, $Res Function(_UploadJob) _then) = __$UploadJobCopyWithImpl;
@override @useResult
$Res call({
 String jobId, String filename, String status, int? totalRows, int processedRows, int skippedRows, int progress, String? errorMessage, String? completedAt
});




}
/// @nodoc
class __$UploadJobCopyWithImpl<$Res>
    implements _$UploadJobCopyWith<$Res> {
  __$UploadJobCopyWithImpl(this._self, this._then);

  final _UploadJob _self;
  final $Res Function(_UploadJob) _then;

/// Create a copy of UploadJob
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jobId = null,Object? filename = null,Object? status = null,Object? totalRows = freezed,Object? processedRows = null,Object? skippedRows = null,Object? progress = null,Object? errorMessage = freezed,Object? completedAt = freezed,}) {
  return _then(_UploadJob(
jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,totalRows: freezed == totalRows ? _self.totalRows : totalRows // ignore: cast_nullable_to_non_nullable
as int?,processedRows: null == processedRows ? _self.processedRows : processedRows // ignore: cast_nullable_to_non_nullable
as int,skippedRows: null == skippedRows ? _self.skippedRows : skippedRows // ignore: cast_nullable_to_non_nullable
as int,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
