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
Match _$MatchFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'sprint':
          return SprintMatch.fromJson(
            json
          );
                case 'duel':
          return DuelMatch.fromJson(
            json
          );
                case 'basta':
          return BastaMatch.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'Match',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$Match {

 String get matchId; GameMode get mode; String get status; int get startTimestamp; int get durationSeconds; Map<String, PlayerState> get players; String? get winnerId;/// Quién creó la partida (el host). Vive en el nodo; todos los clientes
/// pueden saber quién es el host sin estado local.
 String get hostId;/// Marca de desconexión del host a mitad de partida (Camino A en el
/// match): la guardia `onDisconnect` del host la escribe (timestamp de
/// servidor) cuando su conexión cae. `null` = host conectado.
 int? get hostDisconnectedAt;
/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchCopyWith<Match> get copyWith => _$MatchCopyWithImpl<Match>(this as Match, _$identity);

  /// Serializes this Match to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Match&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.status, status) || other.status == status)&&(identical(other.startTimestamp, startTimestamp) || other.startTimestamp == startTimestamp)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other.players, players)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,mode,status,startTimestamp,durationSeconds,const DeepCollectionEquality().hash(players),winnerId,hostId,hostDisconnectedAt);

@override
String toString() {
  return 'Match(matchId: $matchId, mode: $mode, status: $status, startTimestamp: $startTimestamp, durationSeconds: $durationSeconds, players: $players, winnerId: $winnerId, hostId: $hostId, hostDisconnectedAt: $hostDisconnectedAt)';
}


}

/// @nodoc
abstract mixin class $MatchCopyWith<$Res>  {
  factory $MatchCopyWith(Match value, $Res Function(Match) _then) = _$MatchCopyWithImpl;
@useResult
$Res call({
 String matchId, GameMode mode, String status, int startTimestamp, int durationSeconds, Map<String, PlayerState> players, String? winnerId, String hostId, int? hostDisconnectedAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? matchId = null,Object? mode = null,Object? status = null,Object? startTimestamp = null,Object? durationSeconds = null,Object? players = null,Object? winnerId = freezed,Object? hostId = null,Object? hostDisconnectedAt = freezed,}) {
  return _then(_self.copyWith(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startTimestamp: null == startTimestamp ? _self.startTimestamp : startTimestamp // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as Map<String, PlayerState>,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SprintMatch value)?  sprint,TResult Function( DuelMatch value)?  duel,TResult Function( BastaMatch value)?  basta,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SprintMatch() when sprint != null:
return sprint(_that);case DuelMatch() when duel != null:
return duel(_that);case BastaMatch() when basta != null:
return basta(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SprintMatch value)  sprint,required TResult Function( DuelMatch value)  duel,required TResult Function( BastaMatch value)  basta,}){
final _that = this;
switch (_that) {
case SprintMatch():
return sprint(_that);case DuelMatch():
return duel(_that);case BastaMatch():
return basta(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SprintMatch value)?  sprint,TResult? Function( DuelMatch value)?  duel,TResult? Function( BastaMatch value)?  basta,}){
final _that = this;
switch (_that) {
case SprintMatch() when sprint != null:
return sprint(_that);case DuelMatch() when duel != null:
return duel(_that);case BastaMatch() when basta != null:
return basta(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  List<String> wordList,  String text)?  sprint,TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  String dictDirection,  List<TranslationRound> rounds)?  duel,TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  String letter,  int letterSeed,  int spinStartAt,  int roundStartAt,  Map<String, Map<String, String>> answers,  Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes,  List<String> categories,  String roundPhase,  int currentRound,  int totalRounds,  Map<String, int> scores,  Map<String, bool> corrected,  Map<String, bool> ready)?  basta,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SprintMatch() when sprint != null:
return sprint(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.wordList,_that.text);case DuelMatch() when duel != null:
return duel(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.dictDirection,_that.rounds);case BastaMatch() when basta != null:
return basta(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.letter,_that.letterSeed,_that.spinStartAt,_that.roundStartAt,_that.answers,_that.vetoes,_that.categories,_that.roundPhase,_that.currentRound,_that.totalRounds,_that.scores,_that.corrected,_that.ready);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  List<String> wordList,  String text)  sprint,required TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  String dictDirection,  List<TranslationRound> rounds)  duel,required TResult Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  String letter,  int letterSeed,  int spinStartAt,  int roundStartAt,  Map<String, Map<String, String>> answers,  Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes,  List<String> categories,  String roundPhase,  int currentRound,  int totalRounds,  Map<String, int> scores,  Map<String, bool> corrected,  Map<String, bool> ready)  basta,}) {final _that = this;
switch (_that) {
case SprintMatch():
return sprint(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.wordList,_that.text);case DuelMatch():
return duel(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.dictDirection,_that.rounds);case BastaMatch():
return basta(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.letter,_that.letterSeed,_that.spinStartAt,_that.roundStartAt,_that.answers,_that.vetoes,_that.categories,_that.roundPhase,_that.currentRound,_that.totalRounds,_that.scores,_that.corrected,_that.ready);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  List<String> wordList,  String text)?  sprint,TResult? Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  String dictDirection,  List<TranslationRound> rounds)?  duel,TResult? Function( String matchId,  GameMode mode,  String status,  int startTimestamp,  int durationSeconds,  Map<String, PlayerState> players,  String? winnerId,  String hostId,  int? hostDisconnectedAt,  String letter,  int letterSeed,  int spinStartAt,  int roundStartAt,  Map<String, Map<String, String>> answers,  Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes,  List<String> categories,  String roundPhase,  int currentRound,  int totalRounds,  Map<String, int> scores,  Map<String, bool> corrected,  Map<String, bool> ready)?  basta,}) {final _that = this;
switch (_that) {
case SprintMatch() when sprint != null:
return sprint(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.wordList,_that.text);case DuelMatch() when duel != null:
return duel(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.dictDirection,_that.rounds);case BastaMatch() when basta != null:
return basta(_that.matchId,_that.mode,_that.status,_that.startTimestamp,_that.durationSeconds,_that.players,_that.winnerId,_that.hostId,_that.hostDisconnectedAt,_that.letter,_that.letterSeed,_that.spinStartAt,_that.roundStartAt,_that.answers,_that.vetoes,_that.categories,_that.roundPhase,_that.currentRound,_that.totalRounds,_that.scores,_that.corrected,_that.ready);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class SprintMatch extends Match {
  const SprintMatch({required this.matchId, required this.mode, this.status = 'waiting', this.startTimestamp = 0, this.durationSeconds = 60, final  Map<String, PlayerState> players = const <String, PlayerState>{}, this.winnerId, this.hostId = '', this.hostDisconnectedAt, final  List<String> wordList = const <String>[], this.text = '', final  String? $type}): _players = players,_wordList = wordList,$type = $type ?? 'sprint',super._();
  factory SprintMatch.fromJson(Map<String, dynamic> json) => _$SprintMatchFromJson(json);

@override final  String matchId;
@override final  GameMode mode;
@override@JsonKey() final  String status;
@override@JsonKey() final  int startTimestamp;
@override@JsonKey() final  int durationSeconds;
 final  Map<String, PlayerState> _players;
@override@JsonKey() Map<String, PlayerState> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}

@override final  String? winnerId;
/// Quién creó la partida (el host). Vive en el nodo; todos los clientes
/// pueden saber quién es el host sin estado local.
@override@JsonKey() final  String hostId;
/// Marca de desconexión del host a mitad de partida (Camino A en el
/// match): la guardia `onDisconnect` del host la escribe (timestamp de
/// servidor) cuando su conexión cae. `null` = host conectado.
@override final  int? hostDisconnectedAt;
/// Palabras del modo sprint, compartidas por todos los jugadores (paridad).
 final  List<String> _wordList;
/// Palabras del modo sprint, compartidas por todos los jugadores (paridad).
@JsonKey() List<String> get wordList {
  if (_wordList is EqualUnmodifiableListView) return _wordList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wordList);
}

/// Texto del modo sprint (reservado; hoy siempre vacío).
@JsonKey() final  String text;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SprintMatchCopyWith<SprintMatch> get copyWith => _$SprintMatchCopyWithImpl<SprintMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SprintMatchToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SprintMatch&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.status, status) || other.status == status)&&(identical(other.startTimestamp, startTimestamp) || other.startTimestamp == startTimestamp)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&const DeepCollectionEquality().equals(other._wordList, _wordList)&&(identical(other.text, text) || other.text == text));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,mode,status,startTimestamp,durationSeconds,const DeepCollectionEquality().hash(_players),winnerId,hostId,hostDisconnectedAt,const DeepCollectionEquality().hash(_wordList),text);

@override
String toString() {
  return 'Match.sprint(matchId: $matchId, mode: $mode, status: $status, startTimestamp: $startTimestamp, durationSeconds: $durationSeconds, players: $players, winnerId: $winnerId, hostId: $hostId, hostDisconnectedAt: $hostDisconnectedAt, wordList: $wordList, text: $text)';
}


}

/// @nodoc
abstract mixin class $SprintMatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory $SprintMatchCopyWith(SprintMatch value, $Res Function(SprintMatch) _then) = _$SprintMatchCopyWithImpl;
@override @useResult
$Res call({
 String matchId, GameMode mode, String status, int startTimestamp, int durationSeconds, Map<String, PlayerState> players, String? winnerId, String hostId, int? hostDisconnectedAt, List<String> wordList, String text
});




}
/// @nodoc
class _$SprintMatchCopyWithImpl<$Res>
    implements $SprintMatchCopyWith<$Res> {
  _$SprintMatchCopyWithImpl(this._self, this._then);

  final SprintMatch _self;
  final $Res Function(SprintMatch) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? mode = null,Object? status = null,Object? startTimestamp = null,Object? durationSeconds = null,Object? players = null,Object? winnerId = freezed,Object? hostId = null,Object? hostDisconnectedAt = freezed,Object? wordList = null,Object? text = null,}) {
  return _then(SprintMatch(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startTimestamp: null == startTimestamp ? _self.startTimestamp : startTimestamp // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, PlayerState>,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,wordList: null == wordList ? _self._wordList : wordList // ignore: cast_nullable_to_non_nullable
as List<String>,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DuelMatch extends Match {
  const DuelMatch({required this.matchId, required this.mode, this.status = 'waiting', this.startTimestamp = 0, this.durationSeconds = 60, final  Map<String, PlayerState> players = const <String, PlayerState>{}, this.winnerId, this.hostId = '', this.hostDisconnectedAt, this.dictDirection = 'es-en', final  List<TranslationRound> rounds = const <TranslationRound>[], final  String? $type}): _players = players,_rounds = rounds,$type = $type ?? 'duel',super._();
  factory DuelMatch.fromJson(Map<String, dynamic> json) => _$DuelMatchFromJson(json);

@override final  String matchId;
@override final  GameMode mode;
@override@JsonKey() final  String status;
@override@JsonKey() final  int startTimestamp;
@override@JsonKey() final  int durationSeconds;
 final  Map<String, PlayerState> _players;
@override@JsonKey() Map<String, PlayerState> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}

@override final  String? winnerId;
/// Quién creó la partida (el host).
@override@JsonKey() final  String hostId;
/// Marca de desconexión del host a mitad de partida (Camino A en el
/// match); `null` = host conectado.
@override final  int? hostDisconnectedAt;
/// Dirección del diccionario del modo duelo (`es-en`/`en-es`).
@JsonKey() final  String dictDirection;
/// Rondas de traducción del modo duelo, compartidas por ambos jugadores.
 final  List<TranslationRound> _rounds;
/// Rondas de traducción del modo duelo, compartidas por ambos jugadores.
@JsonKey() List<TranslationRound> get rounds {
  if (_rounds is EqualUnmodifiableListView) return _rounds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rounds);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuelMatchCopyWith<DuelMatch> get copyWith => _$DuelMatchCopyWithImpl<DuelMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuelMatchToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuelMatch&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.status, status) || other.status == status)&&(identical(other.startTimestamp, startTimestamp) || other.startTimestamp == startTimestamp)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&(identical(other.dictDirection, dictDirection) || other.dictDirection == dictDirection)&&const DeepCollectionEquality().equals(other._rounds, _rounds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,matchId,mode,status,startTimestamp,durationSeconds,const DeepCollectionEquality().hash(_players),winnerId,hostId,hostDisconnectedAt,dictDirection,const DeepCollectionEquality().hash(_rounds));

@override
String toString() {
  return 'Match.duel(matchId: $matchId, mode: $mode, status: $status, startTimestamp: $startTimestamp, durationSeconds: $durationSeconds, players: $players, winnerId: $winnerId, hostId: $hostId, hostDisconnectedAt: $hostDisconnectedAt, dictDirection: $dictDirection, rounds: $rounds)';
}


}

/// @nodoc
abstract mixin class $DuelMatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory $DuelMatchCopyWith(DuelMatch value, $Res Function(DuelMatch) _then) = _$DuelMatchCopyWithImpl;
@override @useResult
$Res call({
 String matchId, GameMode mode, String status, int startTimestamp, int durationSeconds, Map<String, PlayerState> players, String? winnerId, String hostId, int? hostDisconnectedAt, String dictDirection, List<TranslationRound> rounds
});




}
/// @nodoc
class _$DuelMatchCopyWithImpl<$Res>
    implements $DuelMatchCopyWith<$Res> {
  _$DuelMatchCopyWithImpl(this._self, this._then);

  final DuelMatch _self;
  final $Res Function(DuelMatch) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? mode = null,Object? status = null,Object? startTimestamp = null,Object? durationSeconds = null,Object? players = null,Object? winnerId = freezed,Object? hostId = null,Object? hostDisconnectedAt = freezed,Object? dictDirection = null,Object? rounds = null,}) {
  return _then(DuelMatch(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startTimestamp: null == startTimestamp ? _self.startTimestamp : startTimestamp // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, PlayerState>,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,dictDirection: null == dictDirection ? _self.dictDirection : dictDirection // ignore: cast_nullable_to_non_nullable
as String,rounds: null == rounds ? _self._rounds : rounds // ignore: cast_nullable_to_non_nullable
as List<TranslationRound>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BastaMatch extends Match {
  const BastaMatch({required this.matchId, required this.mode, this.status = 'waiting', this.startTimestamp = 0, this.durationSeconds = 60, final  Map<String, PlayerState> players = const <String, PlayerState>{}, this.winnerId, this.hostId = '', this.hostDisconnectedAt, this.letter = '', this.letterSeed = 0, this.spinStartAt = 0, this.roundStartAt = 0, final  Map<String, Map<String, String>> answers = const <String, Map<String, String>>{}, final  Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes = const <String, Map<String, Map<String, Map<String, bool>>>>{}, final  List<String> categories = const <String>[], this.roundPhase = 'letter', this.currentRound = 1, this.totalRounds = 1, final  Map<String, int> scores = const <String, int>{}, final  Map<String, bool> corrected = const <String, bool>{}, final  Map<String, bool> ready = const <String, bool>{}, final  String? $type}): _players = players,_answers = answers,_vetoes = vetoes,_categories = categories,_scores = scores,_corrected = corrected,_ready = ready,$type = $type ?? 'basta',super._();
  factory BastaMatch.fromJson(Map<String, dynamic> json) => _$BastaMatchFromJson(json);

@override final  String matchId;
@override final  GameMode mode;
@override@JsonKey() final  String status;
@override@JsonKey() final  int startTimestamp;
@override@JsonKey() final  int durationSeconds;
 final  Map<String, PlayerState> _players;
@override@JsonKey() Map<String, PlayerState> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}

@override final  String? winnerId;
/// Quién creó la partida (el host).
@override@JsonKey() final  String hostId;
/// Marca de desconexión del host a mitad de partida (Camino A en el
/// match); `null` = host conectado.
@override final  int? hostDisconnectedAt;
/// Letra de la ronda actual de basta (mayúscula). Solo aplica al modo
/// basta: la fija la ruleta vía `setBastaLetter`, así que arranca vacía.
@JsonKey() final  String letter;
/// Semilla de la ruleta de basta: la publica el host (vía
/// `setBastaLetterSeed`) ANTES de fijar la letra para que TODOS los
/// dispositivos reproduzcan la MISMA animación y aterricen en la misma
/// letra (la letra es una función determinista de esta semilla). 0 = aún
/// no se ha tirado.
@JsonKey() final  int letterSeed;
/// Instante (tiempo de SERVIDOR, ms epoch) en el que TODOS los
/// dispositivos deben arrancar la animación de la ruleta. Lo calcula el
/// host (ahora_servidor + margen) al publicar la semilla; 0 = aún no se ha
/// tirado. Así ambos dispositivos arrancan (y aterrizan) a la vez.
@JsonKey() final  int spinStartAt;
/// Instante (tiempo de SERVIDOR, ms epoch) en el que TODOS los
/// dispositivos deben arrancar el timer de la ronda tras fijar la letra.
/// Lo calcula el host (`serverTime + kRoundStartDelay`) al persistir
/// `letter` + `roundPhase='playing'`. 0 = aún no se ha fijado.
@JsonKey() final  int roundStartAt;
/// Respuestas de basta: `answers[playerId][category] = palabra`.
 final  Map<String, Map<String, String>> _answers;
/// Respuestas de basta: `answers[playerId][category] = palabra`.
@JsonKey() Map<String, Map<String, String>> get answers {
  if (_answers is EqualUnmodifiableMapView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_answers);
}

/// Vetos de basta: `vetoes[ownerId][category][word][voterId] = true`
/// (los usuarios pueden vetar cuantas palabras quieran; el voter entiende
/// por cada palabra impugnada de cada dueño/categoría).
 final  Map<String, Map<String, Map<String, Map<String, bool>>>> _vetoes;
/// Vetos de basta: `vetoes[ownerId][category][word][voterId] = true`
/// (los usuarios pueden vetar cuantas palabras quieran; el voter entiende
/// por cada palabra impugnada de cada dueño/categoría).
@JsonKey() Map<String, Map<String, Map<String, Map<String, bool>>>> get vetoes {
  if (_vetoes is EqualUnmodifiableMapView) return _vetoes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_vetoes);
}

/// Categorías de la ronda, heredadas de la sala al crear el match.
 final  List<String> _categories;
/// Categorías de la ronda, heredadas de la sala al crear el match.
@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// Fase COMPARTIDA de la ronda actual en el nodo (reloj único):
/// 'letter' | 'playing' | 'correcting'. El paso a la vista de podio NO
/// depende del nodo: cada jugador avanza solo al terminar su corrección
/// ([corrected]). El nodo solo vuelve a 'letter' cuando el host arranca la
/// siguiente ronda, y 'results' se escribe únicamente al cerrar la
/// PARTIDA completa ([finishBastaMatch]).
@JsonKey() final  String roundPhase;
/// Ronda actual de la partida (1-based). La avanza el host con
/// `nextBastaRound`; el resto se sincroniza por el watcher.
@JsonKey() final  int currentRound;
/// Total de rondas de la sala (el match es el COMPENDIO de todas ellas).
@JsonKey() final  int totalRounds;
/// Puntos ACUMULADOS por jugador a través de TODAS las rondas
/// (`uid → puntos`). Autoritativo: solo el host lo escribe
/// (`commitBastaScores` / `finishBastaMatch`).
 final  Map<String, int> _scores;
/// Puntos ACUMULADOS por jugador a través de TODAS las rondas
/// (`uid → puntos`). Autoritativo: solo el host lo escribe
/// (`commitBastaScores` / `finishBastaMatch`).
@JsonKey() Map<String, int> get scores {
  if (_scores is EqualUnmodifiableMapView) return _scores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scores);
}

/// Jugadores que TERMINARON su corrección de la ronda
/// (`corrected[uid] = true`). Cada jugador lo escribe al terminar de vetar
/// y pasa a su podio SIN esperar al host. Se resetea en cada ronda
/// (`nextBastaRound`).
 final  Map<String, bool> _corrected;
/// Jugadores que TERMINARON su corrección de la ronda
/// (`corrected[uid] = true`). Cada jugador lo escribe al terminar de vetar
/// y pasa a su podio SIN esperar al host. Se resetea en cada ronda
/// (`nextBastaRound`).
@JsonKey() Map<String, bool> get corrected {
  if (_corrected is EqualUnmodifiableMapView) return _corrected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_corrected);
}

/// Jugadores que marcaron "Listo" en el podio de la ronda
/// (`ready[uid] = true`). Se resetea en cada ronda (`nextBastaRound`);
/// el host no avanza a la siguiente ronda hasta que TODOS los demás
/// jugadores con respuestas han marcado Listo.
 final  Map<String, bool> _ready;
/// Jugadores que marcaron "Listo" en el podio de la ronda
/// (`ready[uid] = true`). Se resetea en cada ronda (`nextBastaRound`);
/// el host no avanza a la siguiente ronda hasta que TODOS los demás
/// jugadores con respuestas han marcado Listo.
@JsonKey() Map<String, bool> get ready {
  if (_ready is EqualUnmodifiableMapView) return _ready;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ready);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BastaMatchCopyWith<BastaMatch> get copyWith => _$BastaMatchCopyWithImpl<BastaMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BastaMatchToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BastaMatch&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.status, status) || other.status == status)&&(identical(other.startTimestamp, startTimestamp) || other.startTimestamp == startTimestamp)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.winnerId, winnerId) || other.winnerId == winnerId)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&(identical(other.letter, letter) || other.letter == letter)&&(identical(other.letterSeed, letterSeed) || other.letterSeed == letterSeed)&&(identical(other.spinStartAt, spinStartAt) || other.spinStartAt == spinStartAt)&&(identical(other.roundStartAt, roundStartAt) || other.roundStartAt == roundStartAt)&&const DeepCollectionEquality().equals(other._answers, _answers)&&const DeepCollectionEquality().equals(other._vetoes, _vetoes)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.roundPhase, roundPhase) || other.roundPhase == roundPhase)&&(identical(other.currentRound, currentRound) || other.currentRound == currentRound)&&(identical(other.totalRounds, totalRounds) || other.totalRounds == totalRounds)&&const DeepCollectionEquality().equals(other._scores, _scores)&&const DeepCollectionEquality().equals(other._corrected, _corrected)&&const DeepCollectionEquality().equals(other._ready, _ready));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,matchId,mode,status,startTimestamp,durationSeconds,const DeepCollectionEquality().hash(_players),winnerId,hostId,hostDisconnectedAt,letter,letterSeed,spinStartAt,roundStartAt,const DeepCollectionEquality().hash(_answers),const DeepCollectionEquality().hash(_vetoes),const DeepCollectionEquality().hash(_categories),roundPhase,currentRound,totalRounds,const DeepCollectionEquality().hash(_scores),const DeepCollectionEquality().hash(_corrected),const DeepCollectionEquality().hash(_ready)]);

@override
String toString() {
  return 'Match.basta(matchId: $matchId, mode: $mode, status: $status, startTimestamp: $startTimestamp, durationSeconds: $durationSeconds, players: $players, winnerId: $winnerId, hostId: $hostId, hostDisconnectedAt: $hostDisconnectedAt, letter: $letter, letterSeed: $letterSeed, spinStartAt: $spinStartAt, roundStartAt: $roundStartAt, answers: $answers, vetoes: $vetoes, categories: $categories, roundPhase: $roundPhase, currentRound: $currentRound, totalRounds: $totalRounds, scores: $scores, corrected: $corrected, ready: $ready)';
}


}

/// @nodoc
abstract mixin class $BastaMatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory $BastaMatchCopyWith(BastaMatch value, $Res Function(BastaMatch) _then) = _$BastaMatchCopyWithImpl;
@override @useResult
$Res call({
 String matchId, GameMode mode, String status, int startTimestamp, int durationSeconds, Map<String, PlayerState> players, String? winnerId, String hostId, int? hostDisconnectedAt, String letter, int letterSeed, int spinStartAt, int roundStartAt, Map<String, Map<String, String>> answers, Map<String, Map<String, Map<String, Map<String, bool>>>> vetoes, List<String> categories, String roundPhase, int currentRound, int totalRounds, Map<String, int> scores, Map<String, bool> corrected, Map<String, bool> ready
});




}
/// @nodoc
class _$BastaMatchCopyWithImpl<$Res>
    implements $BastaMatchCopyWith<$Res> {
  _$BastaMatchCopyWithImpl(this._self, this._then);

  final BastaMatch _self;
  final $Res Function(BastaMatch) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? mode = null,Object? status = null,Object? startTimestamp = null,Object? durationSeconds = null,Object? players = null,Object? winnerId = freezed,Object? hostId = null,Object? hostDisconnectedAt = freezed,Object? letter = null,Object? letterSeed = null,Object? spinStartAt = null,Object? roundStartAt = null,Object? answers = null,Object? vetoes = null,Object? categories = null,Object? roundPhase = null,Object? currentRound = null,Object? totalRounds = null,Object? scores = null,Object? corrected = null,Object? ready = null,}) {
  return _then(BastaMatch(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,startTimestamp: null == startTimestamp ? _self.startTimestamp : startTimestamp // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, PlayerState>,winnerId: freezed == winnerId ? _self.winnerId : winnerId // ignore: cast_nullable_to_non_nullable
as String?,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,letter: null == letter ? _self.letter : letter // ignore: cast_nullable_to_non_nullable
as String,letterSeed: null == letterSeed ? _self.letterSeed : letterSeed // ignore: cast_nullable_to_non_nullable
as int,spinStartAt: null == spinStartAt ? _self.spinStartAt : spinStartAt // ignore: cast_nullable_to_non_nullable
as int,roundStartAt: null == roundStartAt ? _self.roundStartAt : roundStartAt // ignore: cast_nullable_to_non_nullable
as int,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>,vetoes: null == vetoes ? _self._vetoes : vetoes // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, Map<String, Map<String, bool>>>>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,roundPhase: null == roundPhase ? _self.roundPhase : roundPhase // ignore: cast_nullable_to_non_nullable
as String,currentRound: null == currentRound ? _self.currentRound : currentRound // ignore: cast_nullable_to_non_nullable
as int,totalRounds: null == totalRounds ? _self.totalRounds : totalRounds // ignore: cast_nullable_to_non_nullable
as int,scores: null == scores ? _self._scores : scores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,corrected: null == corrected ? _self._corrected : corrected // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,ready: null == ready ? _self._ready : ready // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
