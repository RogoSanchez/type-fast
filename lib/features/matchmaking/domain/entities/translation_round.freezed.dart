// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'translation_round.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TranslationRound {

 String get prompt; List<String> get answers; String get category;
/// Create a copy of TranslationRound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TranslationRoundCopyWith<TranslationRound> get copyWith => _$TranslationRoundCopyWithImpl<TranslationRound>(this as TranslationRound, _$identity);

  /// Serializes this TranslationRound to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TranslationRound&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.answers, answers)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(answers),category);

@override
String toString() {
  return 'TranslationRound(prompt: $prompt, answers: $answers, category: $category)';
}


}

/// @nodoc
abstract mixin class $TranslationRoundCopyWith<$Res>  {
  factory $TranslationRoundCopyWith(TranslationRound value, $Res Function(TranslationRound) _then) = _$TranslationRoundCopyWithImpl;
@useResult
$Res call({
 String prompt, List<String> answers, String category
});




}
/// @nodoc
class _$TranslationRoundCopyWithImpl<$Res>
    implements $TranslationRoundCopyWith<$Res> {
  _$TranslationRoundCopyWithImpl(this._self, this._then);

  final TranslationRound _self;
  final $Res Function(TranslationRound) _then;

/// Create a copy of TranslationRound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? prompt = null,Object? answers = null,Object? category = null,}) {
  return _then(_self.copyWith(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as List<String>,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TranslationRound].
extension TranslationRoundPatterns on TranslationRound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TranslationRound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TranslationRound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TranslationRound value)  $default,){
final _that = this;
switch (_that) {
case _TranslationRound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TranslationRound value)?  $default,){
final _that = this;
switch (_that) {
case _TranslationRound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String prompt,  List<String> answers,  String category)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TranslationRound() when $default != null:
return $default(_that.prompt,_that.answers,_that.category);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String prompt,  List<String> answers,  String category)  $default,) {final _that = this;
switch (_that) {
case _TranslationRound():
return $default(_that.prompt,_that.answers,_that.category);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String prompt,  List<String> answers,  String category)?  $default,) {final _that = this;
switch (_that) {
case _TranslationRound() when $default != null:
return $default(_that.prompt,_that.answers,_that.category);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TranslationRound extends TranslationRound {
  const _TranslationRound({required this.prompt, final  List<String> answers = const <String>[], this.category = ''}): _answers = answers,super._();
  factory _TranslationRound.fromJson(Map<String, dynamic> json) => _$TranslationRoundFromJson(json);

@override final  String prompt;
 final  List<String> _answers;
@override@JsonKey() List<String> get answers {
  if (_answers is EqualUnmodifiableListView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_answers);
}

@override@JsonKey() final  String category;

/// Create a copy of TranslationRound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TranslationRoundCopyWith<_TranslationRound> get copyWith => __$TranslationRoundCopyWithImpl<_TranslationRound>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TranslationRoundToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TranslationRound&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other._answers, _answers)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(_answers),category);

@override
String toString() {
  return 'TranslationRound(prompt: $prompt, answers: $answers, category: $category)';
}


}

/// @nodoc
abstract mixin class _$TranslationRoundCopyWith<$Res> implements $TranslationRoundCopyWith<$Res> {
  factory _$TranslationRoundCopyWith(_TranslationRound value, $Res Function(_TranslationRound) _then) = __$TranslationRoundCopyWithImpl;
@override @useResult
$Res call({
 String prompt, List<String> answers, String category
});




}
/// @nodoc
class __$TranslationRoundCopyWithImpl<$Res>
    implements _$TranslationRoundCopyWith<$Res> {
  __$TranslationRoundCopyWithImpl(this._self, this._then);

  final _TranslationRound _self;
  final $Res Function(_TranslationRound) _then;

/// Create a copy of TranslationRound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? answers = null,Object? category = null,}) {
  return _then(_TranslationRound(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as List<String>,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
