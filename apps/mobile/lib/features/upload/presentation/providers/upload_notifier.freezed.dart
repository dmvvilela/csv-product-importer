// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upload_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UploadState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UploadState()';
}


}

/// @nodoc
class $UploadStateCopyWith<$Res>  {
$UploadStateCopyWith(UploadState _, $Res Function(UploadState) __);
}


/// Adds pattern-matching-related methods to [UploadState].
extension UploadStatePatterns on UploadState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UploadIdle value)?  idle,TResult Function( UploadUploading value)?  uploading,TResult Function( UploadProcessing value)?  processing,TResult Function( UploadDone value)?  done,TResult Function( UploadError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UploadIdle() when idle != null:
return idle(_that);case UploadUploading() when uploading != null:
return uploading(_that);case UploadProcessing() when processing != null:
return processing(_that);case UploadDone() when done != null:
return done(_that);case UploadError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UploadIdle value)  idle,required TResult Function( UploadUploading value)  uploading,required TResult Function( UploadProcessing value)  processing,required TResult Function( UploadDone value)  done,required TResult Function( UploadError value)  error,}){
final _that = this;
switch (_that) {
case UploadIdle():
return idle(_that);case UploadUploading():
return uploading(_that);case UploadProcessing():
return processing(_that);case UploadDone():
return done(_that);case UploadError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UploadIdle value)?  idle,TResult? Function( UploadUploading value)?  uploading,TResult? Function( UploadProcessing value)?  processing,TResult? Function( UploadDone value)?  done,TResult? Function( UploadError value)?  error,}){
final _that = this;
switch (_that) {
case UploadIdle() when idle != null:
return idle(_that);case UploadUploading() when uploading != null:
return uploading(_that);case UploadProcessing() when processing != null:
return processing(_that);case UploadDone() when done != null:
return done(_that);case UploadError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( int uploadProgress)?  uploading,TResult Function( UploadJob job)?  processing,TResult Function( UploadJob job)?  done,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UploadIdle() when idle != null:
return idle();case UploadUploading() when uploading != null:
return uploading(_that.uploadProgress);case UploadProcessing() when processing != null:
return processing(_that.job);case UploadDone() when done != null:
return done(_that.job);case UploadError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( int uploadProgress)  uploading,required TResult Function( UploadJob job)  processing,required TResult Function( UploadJob job)  done,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case UploadIdle():
return idle();case UploadUploading():
return uploading(_that.uploadProgress);case UploadProcessing():
return processing(_that.job);case UploadDone():
return done(_that.job);case UploadError():
return error(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( int uploadProgress)?  uploading,TResult? Function( UploadJob job)?  processing,TResult? Function( UploadJob job)?  done,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case UploadIdle() when idle != null:
return idle();case UploadUploading() when uploading != null:
return uploading(_that.uploadProgress);case UploadProcessing() when processing != null:
return processing(_that.job);case UploadDone() when done != null:
return done(_that.job);case UploadError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class UploadIdle implements UploadState {
  const UploadIdle();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'UploadState.idle()';
}


}




/// @nodoc


class UploadUploading implements UploadState {
  const UploadUploading({this.uploadProgress = 0});
  

@JsonKey() final  int uploadProgress;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadUploadingCopyWith<UploadUploading> get copyWith => _$UploadUploadingCopyWithImpl<UploadUploading>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadUploading&&(identical(other.uploadProgress, uploadProgress) || other.uploadProgress == uploadProgress));
}


@override
int get hashCode => Object.hash(runtimeType,uploadProgress);

@override
String toString() {
  return 'UploadState.uploading(uploadProgress: $uploadProgress)';
}


}

/// @nodoc
abstract mixin class $UploadUploadingCopyWith<$Res> implements $UploadStateCopyWith<$Res> {
  factory $UploadUploadingCopyWith(UploadUploading value, $Res Function(UploadUploading) _then) = _$UploadUploadingCopyWithImpl;
@useResult
$Res call({
 int uploadProgress
});




}
/// @nodoc
class _$UploadUploadingCopyWithImpl<$Res>
    implements $UploadUploadingCopyWith<$Res> {
  _$UploadUploadingCopyWithImpl(this._self, this._then);

  final UploadUploading _self;
  final $Res Function(UploadUploading) _then;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uploadProgress = null,}) {
  return _then(UploadUploading(
uploadProgress: null == uploadProgress ? _self.uploadProgress : uploadProgress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class UploadProcessing implements UploadState {
  const UploadProcessing({required this.job});
  

 final  UploadJob job;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadProcessingCopyWith<UploadProcessing> get copyWith => _$UploadProcessingCopyWithImpl<UploadProcessing>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadProcessing&&(identical(other.job, job) || other.job == job));
}


@override
int get hashCode => Object.hash(runtimeType,job);

@override
String toString() {
  return 'UploadState.processing(job: $job)';
}


}

/// @nodoc
abstract mixin class $UploadProcessingCopyWith<$Res> implements $UploadStateCopyWith<$Res> {
  factory $UploadProcessingCopyWith(UploadProcessing value, $Res Function(UploadProcessing) _then) = _$UploadProcessingCopyWithImpl;
@useResult
$Res call({
 UploadJob job
});


$UploadJobCopyWith<$Res> get job;

}
/// @nodoc
class _$UploadProcessingCopyWithImpl<$Res>
    implements $UploadProcessingCopyWith<$Res> {
  _$UploadProcessingCopyWithImpl(this._self, this._then);

  final UploadProcessing _self;
  final $Res Function(UploadProcessing) _then;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? job = null,}) {
  return _then(UploadProcessing(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as UploadJob,
  ));
}

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UploadJobCopyWith<$Res> get job {
  
  return $UploadJobCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}

/// @nodoc


class UploadDone implements UploadState {
  const UploadDone({required this.job});
  

 final  UploadJob job;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadDoneCopyWith<UploadDone> get copyWith => _$UploadDoneCopyWithImpl<UploadDone>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadDone&&(identical(other.job, job) || other.job == job));
}


@override
int get hashCode => Object.hash(runtimeType,job);

@override
String toString() {
  return 'UploadState.done(job: $job)';
}


}

/// @nodoc
abstract mixin class $UploadDoneCopyWith<$Res> implements $UploadStateCopyWith<$Res> {
  factory $UploadDoneCopyWith(UploadDone value, $Res Function(UploadDone) _then) = _$UploadDoneCopyWithImpl;
@useResult
$Res call({
 UploadJob job
});


$UploadJobCopyWith<$Res> get job;

}
/// @nodoc
class _$UploadDoneCopyWithImpl<$Res>
    implements $UploadDoneCopyWith<$Res> {
  _$UploadDoneCopyWithImpl(this._self, this._then);

  final UploadDone _self;
  final $Res Function(UploadDone) _then;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? job = null,}) {
  return _then(UploadDone(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as UploadJob,
  ));
}

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UploadJobCopyWith<$Res> get job {
  
  return $UploadJobCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}

/// @nodoc


class UploadError implements UploadState {
  const UploadError({required this.message});
  

 final  String message;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadErrorCopyWith<UploadError> get copyWith => _$UploadErrorCopyWithImpl<UploadError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'UploadState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $UploadErrorCopyWith<$Res> implements $UploadStateCopyWith<$Res> {
  factory $UploadErrorCopyWith(UploadError value, $Res Function(UploadError) _then) = _$UploadErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UploadErrorCopyWithImpl<$Res>
    implements $UploadErrorCopyWith<$Res> {
  _$UploadErrorCopyWithImpl(this._self, this._then);

  final UploadError _self;
  final $Res Function(UploadError) _then;

/// Create a copy of UploadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(UploadError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
