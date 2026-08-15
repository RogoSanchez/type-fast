// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Match {

 String get matchId; GameMode get mode; String get status; int get startTimestamp; int get durationSeconds; List<String> get wordList; String get text;/// Dirección del diccionario del modo duelo (`es-en`/`en-es`).
 String get dictDirection; List<TranslationRound> get rounds; Map<String, PlayerState> get players; String? get winnerId;
/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchCopyWith<Match> get copyWith => _$MatchCopyWithImpl<Match>(this as Match, _$identity);

  /// Serializes this Match to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Match&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.status, status) || other.status == status)&&(identical(other.startTimestamp, startTimestamp) || other.startTimestamp == startTimestamp)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other.wordList, wordList)&&(identical(other.text, text) || other.text == text)&&(identical(other.dictDirection, dictDirection) || other.dictDirection == dictDirection)&&const DeepCollectionEquality().equals(other.rounds, rounds)&&const DeepCollectionEquality().equals(other.players, players)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,mode,status,startTimestamp,durationSeconds,const DeepCollectionEquality().hash(wordList),text,dictDirection,const DeepCollectionEquality().hash(rounds),const DeepCollectionEquality().hash(players),winnerId);

@override
String toString() {
  return 'Match(matchId: $matchId, mode: $mode, status: $status, startTimestamp: $startTimestamp, durationSeconds: $durationSeconds, wordList: $wordList, text: $text, dictDirection: $dictDirection, rounds: $rounds, players: $players, winnerId: $winnerId)';
}


}

/// @nodoc
abstract mixin class $MatchCopyWith<$Res>  {
  factory $MatchCopyWith(Match value, $Res Function(Match) _then) = _$MatchCopyWithImpl;
@useResult
$Res call({
 String matchId, GameMode mode, String status, int startTimestamp, int durationSeconds, List<String> wordList, String text, String dictDirection, List<TranslationRound> rounds, Map<String, PlayerState> players, String? winnerId
});




}
/// @nodoc
class _$MatchCopyWithImpl<$Res>
    implements $MatchCopyWith<$Res> {
  _$MatchCopyWithImpl(this._self, this._then);

  final Match _self;
  final $Res Function(Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matchId = null,Object? mode = null,Object? status = null,Object? startTimestamp = null,Object? durationSeconds = null,Object? wordList = null,Object? text = null,Object? dictDirection = null,Object? rounds = null,Object? players = null,Object? winnerId = freezed,}) {
  return _then(_self.copyWith(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startTimestamp: null == startTimestamp ? _self.startTimestamp : startTimestamp // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,wordList: null == wordList ? _self.wordList : wordList // ignore: cast_nullable_to_non_nullable
as List<String>,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,dictDirection: null == dictDirection ? _self.dictDirection : dictDirection // ignore: cast_nullable_to_non_nullable
as String,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as List<TranslationRound>,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as Map<String, PlayerState>,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Match].
extension MatchPatterns on Match {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Match value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Match() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Match value)  $default,){
final _that = this;
switch (_that) {
case _Match():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Match value)?  $default,){
final _that = this;
switch (_that) {
case _Match() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  List<String> wordList,  String text,  String dictDirection,  List<TranslationRound> rounds,  Map<String, PlayerState> players,  String? winnerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.wordList,_that.text,_that.dictDirection,_that.rounds,_that.players,_that.winnerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  List<String> wordList,  String text,  String dictDirection,  List<TranslationRound> rounds,  Map<String, PlayerState> players,  String? winnerId)  $default,) {final _that = this;
switch (_that) {
case _Match():
return $default(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.wordList,_that.text,_that.dictDirection,_that.rounds,_that.players,_that.winnerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  List<String> wordList,  String text,  String dictDirection,  List<TranslationRound> rounds,  Map<String, PlayerState> players,  String? winnerId)?  $default,) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.wordList,_that.text,_that.dictDirection,_that.rounds,_that.players,_that.winnerId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Match extends Match {
  const _Match({required this.matchId, required this.mode, this.status = 'waiting', this.startTimestamp = 0, this.durationSeconds = 60, final  List<String> wordList = const <String>[], this.text = '', this.dictDirection = 'es-en', final  List<TranslationRound> rounds = const <TranslationRound>[], final  Map<String, PlayerState> players = const <String, PlayerState>{}, this.winnerId}): _wordList = wordList,_rounds = rounds,_players = players,super._();
  factory _Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);

@override final  String matchId;
@override final  GameMode mode;
@override@JsonKey() final  String status;
@override@JsonKey() final  int startTimestamp;
@override@JsonKey() final  int durationSeconds;
 final  List<String> _wordList;
@override@JsonKey() List<String> get wordList {
  if (_wordList is EqualUnmodifiableListView) return _wordList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wordList);
}

@override@JsonKey() final  String text;
/// Dirección del diccionario del modo duelo (`es-en`/`en-es`).
@override@JsonKey() final  String dictDirection;
 final  List<TranslationRound> _rounds;
@override@JsonKey() List<TranslationRound> get rounds {
  if (_rounds is EqualUnmodifiableListView) return _rounds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rounds);
}

 final  Map<String, PlayerState> _players;
@override@JsonKey() Map<String, PlayerState> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}

@override final  String? winnerId;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchCopyWith<_Match> get copyWith => __$MatchCopyWithImpl<_Match>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Match&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.status, status) || other.status == status)&&(identical(other.startTimestamp, startTimestamp) || other.startTimestamp == startTimestamp)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other._wordList, _wordList)&&(identical(other.text, text) || other.text == text)&&(identical(other.dictDirection, dictDirection) || other.dictDirection == dictDirection)&&const DeepCollectionEquality().equals(other._rounds, _rounds)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,mode,status,startTimestamp,durationSeconds,const DeepCollectionEquality().hash(_wordList),text,dictDirection,const DeepCollectionEquality().hash(_rounds),const DeepCollectionEquality().hash(_players),winnerId);

@override
String toString() {
  return 'Match(matchId: $matchId, mode: $mode, status: $status, startTimestamp: $startTimestamp, durationSeconds: $durationSeconds, wordList: $wordList, text: $text, dictDirection: $dictDirection, rounds: $rounds, players: $players, winnerId: $winnerId)';
}


}

/// @nodoc
abstract mixin class _$MatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory _$MatchCopyWith(_Match value, $Res Function(_Match) _then) = __$MatchCopyWithImpl;
@override @useResult
$Res call({
 String matchId, GameMode mode, String status, int startTimestamp, int durationSeconds, List<String> wordList, String text, String dictDirection, List<TranslationRound> rounds, Map<String, PlayerState> players, String? winnerId
});




}
/// @nodoc
class __$MatchCopyWithImpl<$Res>
    implements _$MatchCopyWith<$Res> {
  __$MatchCopyWithImpl(this._self, this._then);

  final _Match _self;
  final $Res Function(_Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? mode = null,Object? status = null,Object? startTimestamp = null,Object? durationSeconds = null,Object? wordList = null,Object? text = null,Object? dictDirection = null,Object? rounds = null,Object? players = null,Object? winnerId = freezed,}) {
  return _then(_Match(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startTimestamp: null == startTimestamp ? _self.startTimestamp : startTimestamp // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,wordList: null == wordList ? _self._wordList : wordList // ignore: cast_nullable_to_non_nullable
as List<String>,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,dictDirection: null == dictDirection ? _self.dictDirection : dictDirection // ignore: cast_nullable_to_non_nullable
as String,rounds: null == rounds ? _self._rounds : rounds // ignore: cast_nullable_to_non_nullable
as List<TranslationRound>,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, PlayerState>,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
