// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Room {

 String get id; String get hostId; String get hostName; GameMode get mode; String get code; RoomVisibility get visibility; int get maxPlayers; int get timerSeconds; String get status;/// Dirección del diccionario del modo Duelo (clave estable: `es-en`/`en-es`).
/// Solo aplica al modo duelo; en sprint se ignora.
 String get dictDirection;/// Categoría del diccionario elegida por el host (`''` = todas).
/// Solo aplica al modo duelo; en sprint se ignora.
 String get category;/// Número de rondas de la partida. Solo aplica al modo basta; en duel y
/// sprint se ignora.
 int get rounds;/// Categorías de la ronda de basta (las fija el host al crear la sala).
/// Solo aplica al modo basta; vacío en duel y sprint.
 List<String> get categories; int get createdAt; String? get matchId; Map<String, RoomPlayer> get players;
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomCopyWith<Room> get copyWith => _$RoomCopyWithImpl<Room>(this as Room, _$identity);

  /// Serializes this Room to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Room&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.code, code) || other.code == code)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.timerSeconds, timerSeconds) || other.timerSeconds == timerSeconds)&&(identical(other.status, status) || other.status == status)&&(identical(other.dictDirection, dictDirection) || other.dictDirection == dictDirection)&&(identical(other.category, category) || other.category == category)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&const DeepCollectionEquality().equals(other.players, players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,hostId,hostName,mode,code,visibility,maxPlayers,timerSeconds,status,dictDirection,category,rounds,const DeepCollectionEquality().hash(categories),createdAt,matchId,const DeepCollectionEquality().hash(players));

@override
String toString() {
  return 'Room(id: $id, hostId: $hostId, hostName: $hostName, mode: $mode, code: $code, visibility: $visibility, maxPlayers: $maxPlayers, timerSeconds: $timerSeconds, status: $status, dictDirection: $dictDirection, category: $category, rounds: $rounds, categories: $categories, createdAt: $createdAt, matchId: $matchId, players: $players)';
}


}

/// @nodoc
abstract mixin class $RoomCopyWith<$Res>  {
  factory $RoomCopyWith(Room value, $Res Function(Room) _then) = _$RoomCopyWithImpl;
@useResult
$Res call({
 String id, String hostId, String hostName, GameMode mode, String code, RoomVisibility visibility, int maxPlayers, int timerSeconds, String status, String dictDirection, String category, int rounds, List<String> categories, int createdAt, String? matchId, Map<String, RoomPlayer> players
});




}
/// @nodoc
class _$RoomCopyWithImpl<$Res>
    implements $RoomCopyWith<$Res> {
  _$RoomCopyWithImpl(this._self, this._then);

  final Room _self;
  final $Res Function(Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hostId = null,Object? hostName = null,Object? mode = null,Object? code = null,Object? visibility = null,Object? maxPlayers = null,Object? timerSeconds = null,Object? status = null,Object? dictDirection = null,Object? category = null,Object? rounds = null,Object? categories = null,Object? createdAt = null,Object? matchId = freezed,Object? players = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RoomVisibility,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,timerSeconds: null == timerSeconds ? _self.timerSeconds : timerSeconds // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,dictDirection: null == dictDirection ? _self.dictDirection : dictDirection // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
as Map<String, RoomPlayer>,
  ));
}

}


/// Adds pattern-matching-related methods to [Room].
extension RoomPatterns on Room {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Room value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Room value)  $default,){
final _that = this;
switch (_that) {
case _Room():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Room value)?  $default,){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  String dictDirection,  String category,  int rounds,  List<String> categories,  int createdAt,  String? matchId,  Map<String, RoomPlayer> players)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.dictDirection,_that.category,_that.rounds,_that.categories,_that.createdAt,_that.matchId,_that.players);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  String dictDirection,  String category,  int rounds,  List<String> categories,  int createdAt,  String? matchId,  Map<String, RoomPlayer> players)  $default,) {final _that = this;
switch (_that) {
case _Room():
return $default(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.dictDirection,_that.category,_that.rounds,_that.categories,_that.createdAt,_that.matchId,_that.players);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  String dictDirection,  String category,  int rounds,  List<String> categories,  int createdAt,  String? matchId,  Map<String, RoomPlayer> players)?  $default,) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.dictDirection,_that.category,_that.rounds,_that.categories,_that.createdAt,_that.matchId,_that.players);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Room extends Room {
  const _Room({required this.id, required this.hostId, required this.hostName, required this.mode, required this.code, this.visibility = RoomVisibility.public, required this.maxPlayers, required this.timerSeconds, this.status = 'lobby', this.dictDirection = 'es-en', this.category = '', this.rounds = 5, final  List<String> categories = const <String>[], required this.createdAt, this.matchId, final  Map<String, RoomPlayer> players = const <String, RoomPlayer>{}}): _categories = categories,_players = players,super._();
  factory _Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);

@override final  String id;
@override final  String hostId;
@override final  String hostName;
@override final  GameMode mode;
@override final  String code;
@override@JsonKey() final  RoomVisibility visibility;
@override final  int maxPlayers;
@override final  int timerSeconds;
@override@JsonKey() final  String status;
/// Dirección del diccionario del modo Duelo (clave estable: `es-en`/`en-es`).
/// Solo aplica al modo duelo; en sprint se ignora.
@override@JsonKey() final  String dictDirection;
/// Categoría del diccionario elegida por el host (`''` = todas).
/// Solo aplica al modo duelo; en sprint se ignora.
@override@JsonKey() final  String category;
/// Número de rondas de la partida. Solo aplica al modo basta; en duel y
/// sprint se ignora.
@override@JsonKey() final  int rounds;
/// Categorías de la ronda de basta (las fija el host al crear la sala).
/// Solo aplica al modo basta; vacío en duel y sprint.
 final  List<String> _categories;
/// Categorías de la ronda de basta (las fija el host al crear la sala).
/// Solo aplica al modo basta; vacío en duel y sprint.
@override@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override final  int createdAt;
@override final  String? matchId;
 final  Map<String, RoomPlayer> _players;
@override@JsonKey() Map<String, RoomPlayer> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}


/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomCopyWith<_Room> get copyWith => __$RoomCopyWithImpl<_Room>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Room&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.code, code) || other.code == code)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.timerSeconds, timerSeconds) || other.timerSeconds == timerSeconds)&&(identical(other.status, status) || other.status == status)&&(identical(other.dictDirection, dictDirection) || other.dictDirection == dictDirection)&&(identical(other.category, category) || other.category == category)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&const DeepCollectionEquality().equals(other._players, _players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,hostId,hostName,mode,code,visibility,maxPlayers,timerSeconds,status,dictDirection,category,rounds,const DeepCollectionEquality().hash(_categories),createdAt,matchId,const DeepCollectionEquality().hash(_players));

@override
String toString() {
  return 'Room(id: $id, hostId: $hostId, hostName: $hostName, mode: $mode, code: $code, visibility: $visibility, maxPlayers: $maxPlayers, timerSeconds: $timerSeconds, status: $status, dictDirection: $dictDirection, category: $category, rounds: $rounds, categories: $categories, createdAt: $createdAt, matchId: $matchId, players: $players)';
}


}

/// @nodoc
abstract mixin class _$RoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory _$RoomCopyWith(_Room value, $Res Function(_Room) _then) = __$RoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String hostId, String hostName, GameMode mode, String code, RoomVisibility visibility, int maxPlayers, int timerSeconds, String status, String dictDirection, String category, int rounds, List<String> categories, int createdAt, String? matchId, Map<String, RoomPlayer> players
});




}
/// @nodoc
class __$RoomCopyWithImpl<$Res>
    implements _$RoomCopyWith<$Res> {
  __$RoomCopyWithImpl(this._self, this._then);

  final _Room _self;
  final $Res Function(_Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostId = null,Object? hostName = null,Object? mode = null,Object? code = null,Object? visibility = null,Object? maxPlayers = null,Object? timerSeconds = null,Object? status = null,Object? dictDirection = null,Object? category = null,Object? rounds = null,Object? categories = null,Object? createdAt = null,Object? matchId = freezed,Object? players = null,}) {
  return _then(_Room(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RoomVisibility,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,timerSeconds: null == timerSeconds ? _self.timerSeconds : timerSeconds // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,dictDirection: null == dictDirection ? _self.dictDirection : dictDirection // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, RoomPlayer>,
  ));
}


}

// dart format on
