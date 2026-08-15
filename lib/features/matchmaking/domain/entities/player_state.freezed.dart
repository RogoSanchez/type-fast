// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlayerState {

 String get displayName; double get progress; int get currentIndex; int get errors; double get wpm; bool get finished; int get finishTimestamp; int get score; int get skips;
/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlayerStateCopyWith<PlayerState> get copyWith => _$PlayerStateCopyWithImpl<PlayerState>(this as PlayerState, _$identity);

  /// Serializes this PlayerState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlayerState&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.currentIndex, currentIndex) || other.currentIndex == currentIndex)&&(identical(other.errors, errors) || other.errors == errors)&&(identical(other.wpm, wpm) || other.wpm == wpm)&&(identical(other.finished, finished) || other.finished == finished)&&(identical(other.finishTimestamp, finishTimestamp) || other.finishTimestamp == finishTimestamp)&&(identical(other.score, score) || other.score == score)&&(identical(other.skips, skips) || other.skips == skips));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,displayName,progress,currentIndex,errors,wpm,finished,finishTimestamp,score,skips);

@override
String toString() {
  return 'PlayerState(displayName: $displayName, progress: $progress, currentIndex: $currentIndex, errors: $errors, wpm: $wpm, finished: $finished, finishTimestamp: $finishTimestamp, score: $score, skips: $skips)';
}


}

/// @nodoc
abstract mixin class $PlayerStateCopyWith<$Res>  {
  factory $PlayerStateCopyWith(PlayerState value, $Res Function(PlayerState) _then) = _$PlayerStateCopyWithImpl;
@useResult
$Res call({
 String displayName, double progress, int currentIndex, int errors, double wpm, bool finished, int finishTimestamp, int score, int skips
});




}
/// @nodoc
class _$PlayerStateCopyWithImpl<$Res>
    implements $PlayerStateCopyWith<$Res> {
  _$PlayerStateCopyWithImpl(this._self, this._then);

  final PlayerState _self;
  final $Res Function(PlayerState) _then;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = null,Object? progress = null,Object? currentIndex = null,Object? errors = null,Object? wpm = null,Object? finished = null,Object? finishTimestamp = null,Object? score = null,Object? skips = null,}) {
  return _then(_self.copyWith(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,currentIndex: null == currentIndex ? _self.currentIndex : currentIndex // ignore: cast_nullable_to_non_nullable
as int,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as int,wpm: null == wpm ? _self.wpm : wpm // ignore: cast_nullable_to_non_nullable
as double,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,finishTimestamp: null == finishTimestamp ? _self.finishTimestamp : finishTimestamp // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,skips: null == skips ? _self.skips : skips // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PlayerState].
extension PlayerStatePatterns on PlayerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlayerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlayerState value)  $default,){
final _that = this;
switch (_that) {
case _PlayerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlayerState value)?  $default,){
final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String displayName,  double progress,  int currentIndex,  int errors,  double wpm,  bool finished,  int finishTimestamp,  int score,  int skips)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
return $default(_that.displayName,_that.progress,_that.currentIndex,_that.errors,_that.wpm,_that.finished,_that.finishTimestamp,_that.score,_that.skips);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String displayName,  double progress,  int currentIndex,  int errors,  double wpm,  bool finished,  int finishTimestamp,  int score,  int skips)  $default,) {final _that = this;
switch (_that) {
case _PlayerState():
return $default(_that.displayName,_that.progress,_that.currentIndex,_that.errors,_that.wpm,_that.finished,_that.finishTimestamp,_that.score,_that.skips);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String displayName,  double progress,  int currentIndex,  int errors,  double wpm,  bool finished,  int finishTimestamp,  int score,  int skips)?  $default,) {final _that = this;
switch (_that) {
case _PlayerState() when $default != null:
return $default(_that.displayName,_that.progress,_that.currentIndex,_that.errors,_that.wpm,_that.finished,_that.finishTimestamp,_that.score,_that.skips);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlayerState implements PlayerState {
  const _PlayerState({this.displayName = '', this.progress = 0, this.currentIndex = 0, this.errors = 0, this.wpm = 0, this.finished = false, this.finishTimestamp = 0, this.score = 0, this.skips = 0});
  factory _PlayerState.fromJson(Map<String, dynamic> json) => _$PlayerStateFromJson(json);

@override@JsonKey() final  String displayName;
@override@JsonKey() final  double progress;
@override@JsonKey() final  int currentIndex;
@override@JsonKey() final  int errors;
@override@JsonKey() final  double wpm;
@override@JsonKey() final  bool finished;
@override@JsonKey() final  int finishTimestamp;
@override@JsonKey() final  int score;
@override@JsonKey() final  int skips;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlayerStateCopyWith<_PlayerState> get copyWith => __$PlayerStateCopyWithImpl<_PlayerState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlayerStateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlayerState&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.currentIndex, currentIndex) || other.currentIndex == currentIndex)&&(identical(other.errors, errors) || other.errors == errors)&&(identical(other.wpm, wpm) || other.wpm == wpm)&&(identical(other.finished, finished) || other.finished == finished)&&(identical(other.finishTimestamp, finishTimestamp) || other.finishTimestamp == finishTimestamp)&&(identical(other.score, score) || other.score == score)&&(identical(other.skips, skips) || other.skips == skips));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,displayName,progress,currentIndex,errors,wpm,finished,finishTimestamp,score,skips);

@override
String toString() {
  return 'PlayerState(displayName: $displayName, progress: $progress, currentIndex: $currentIndex, errors: $errors, wpm: $wpm, finished: $finished, finishTimestamp: $finishTimestamp, score: $score, skips: $skips)';
}


}

/// @nodoc
abstract mixin class _$PlayerStateCopyWith<$Res> implements $PlayerStateCopyWith<$Res> {
  factory _$PlayerStateCopyWith(_PlayerState value, $Res Function(_PlayerState) _then) = __$PlayerStateCopyWithImpl;
@override @useResult
$Res call({
 String displayName, double progress, int currentIndex, int errors, double wpm, bool finished, int finishTimestamp, int score, int skips
});




}
/// @nodoc
class __$PlayerStateCopyWithImpl<$Res>
    implements _$PlayerStateCopyWith<$Res> {
  __$PlayerStateCopyWithImpl(this._self, this._then);

  final _PlayerState _self;
  final $Res Function(_PlayerState) _then;

/// Create a copy of PlayerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = null,Object? progress = null,Object? currentIndex = null,Object? errors = null,Object? wpm = null,Object? finished = null,Object? finishTimestamp = null,Object? score = null,Object? skips = null,}) {
  return _then(_PlayerState(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double,currentIndex: null == currentIndex ? _self.currentIndex : currentIndex // ignore: cast_nullable_to_non_nullable
as int,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as int,wpm: null == wpm ? _self.wpm : wpm // ignore: cast_nullable_to_non_nullable
as double,finished: null == finished ? _self.finished : finished // ignore: cast_nullable_to_non_nullable
as bool,finishTimestamp: null == finishTimestamp ? _self.finishTimestamp : finishTimestamp // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,skips: null == skips ? _self.skips : skips // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
