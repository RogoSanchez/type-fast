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
Room _$RoomFromJson(
  Map<String, dynamic> json
) {
        switch (json['runtimeType']) {
                  case 'sprint':
          return SprintRoom.fromJson(
            json
          );
                case 'duel':
          return DuelRoom.fromJson(
            json
          );
                case 'basta':
          return BastaRoom.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'runtimeType',
  'Room',
  'Invalid union type "${json['runtimeType']}"!'
);
        }
      
}

/// @nodoc
mixin _$Room {

 String get id; String get hostId; String get hostName; GameMode get mode; String get code; RoomVisibility get visibility; int get maxPlayers; int get timerSeconds; String get status; int get createdAt; String? get matchId;/// Instante (ms epoch) en que el host perdió la conexión y la guardia
/// `onDisconnect` dejó la sala en `status == 'paused'`. `null` mientras el
/// host está conectado o la sala no está en pausa.
 int? get hostDisconnectedAt; Map<String, RoomPlayer> get players;
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomCopyWith<Room> get copyWith => _$RoomCopyWithImpl<Room>(this as Room, _$identity);

  /// Serializes this Room to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Room&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.code, code) || other.code == code)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.timerSeconds, timerSeconds) || other.timerSeconds == timerSeconds)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&const DeepCollectionEquality().equals(other.players, players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,hostId,hostName,mode,code,visibility,maxPlayers,timerSeconds,status,createdAt,matchId,hostDisconnectedAt,const DeepCollectionEquality().hash(players));

@override
String toString() {
  return 'Room(id: $id, hostId: $hostId, hostName: $hostName, mode: $mode, code: $code, visibility: $visibility, maxPlayers: $maxPlayers, timerSeconds: $timerSeconds, status: $status, createdAt: $createdAt, matchId: $matchId, hostDisconnectedAt: $hostDisconnectedAt, players: $players)';
}


}

/// @nodoc
abstract mixin class $RoomCopyWith<$Res>  {
  factory $RoomCopyWith(Room value, $Res Function(Room) _then) = _$RoomCopyWithImpl;
@useResult
$Res call({
 String id, String hostId, String hostName, GameMode mode, String code, RoomVisibility visibility, int maxPlayers, int timerSeconds, String status, int createdAt, String? matchId, int? hostDisconnectedAt, Map<String, RoomPlayer> players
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hostId = null,Object? hostName = null,Object? mode = null,Object? code = null,Object? visibility = null,Object? maxPlayers = null,Object? timerSeconds = null,Object? status = null,Object? createdAt = null,Object? matchId = freezed,Object? hostDisconnectedAt = freezed,Object? players = null,}) {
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
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,players: null == players ? _self.players : players // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SprintRoom value)?  sprint,TResult Function( DuelRoom value)?  duel,TResult Function( BastaRoom value)?  basta,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SprintRoom() when sprint != null:
return sprint(_that);case DuelRoom() when duel != null:
return duel(_that);case BastaRoom() when basta != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SprintRoom value)  sprint,required TResult Function( DuelRoom value)  duel,required TResult Function( BastaRoom value)  basta,}){
final _that = this;
switch (_that) {
case SprintRoom():
return sprint(_that);case DuelRoom():
return duel(_that);case BastaRoom():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SprintRoom value)?  sprint,TResult? Function( DuelRoom value)?  duel,TResult? Function( BastaRoom value)?  basta,}){
final _that = this;
switch (_that) {
case SprintRoom() when sprint != null:
return sprint(_that);case DuelRoom() when duel != null:
return duel(_that);case BastaRoom() when basta != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players)?  sprint,TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players,  String dictDirection,  String category)?  duel,TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players,  int rounds,  List<String> categories)?  basta,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SprintRoom() when sprint != null:
return sprint(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players);case DuelRoom() when duel != null:
return duel(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players,_that.dictDirection,_that.category);case BastaRoom() when basta != null:
return basta(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players,_that.rounds,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players)  sprint,required TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players,  String dictDirection,  String category)  duel,required TResult Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players,  int rounds,  List<String> categories)  basta,}) {final _that = this;
switch (_that) {
case SprintRoom():
return sprint(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players);case DuelRoom():
return duel(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players,_that.dictDirection,_that.category);case BastaRoom():
return basta(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players,_that.rounds,_that.categories);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players)?  sprint,TResult? Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players,  String dictDirection,  String category)?  duel,TResult? Function( String id,  String hostId,  String hostName,  GameMode mode,  String code,  RoomVisibility visibility,  int maxPlayers,  int timerSeconds,  String status,  int createdAt,  String? matchId,  int? hostDisconnectedAt,  Map<String, RoomPlayer> players,  int rounds,  List<String> categories)?  basta,}) {final _that = this;
switch (_that) {
case SprintRoom() when sprint != null:
return sprint(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players);case DuelRoom() when duel != null:
return duel(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players,_that.dictDirection,_that.category);case BastaRoom() when basta != null:
return basta(_that.id,_that.hostId,_that.hostName,_that.mode,_that.code,_that.visibility,_that.maxPlayers,_that.timerSeconds,_that.status,_that.createdAt,_that.matchId,_that.hostDisconnectedAt,_that.players,_that.rounds,_that.categories);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class SprintRoom extends Room {
  const SprintRoom({required this.id, required this.hostId, required this.hostName, required this.mode, required this.code, this.visibility = RoomVisibility.public, required this.maxPlayers, required this.timerSeconds, this.status = 'lobby', required this.createdAt, this.matchId, this.hostDisconnectedAt, final  Map<String, RoomPlayer> players = const <String, RoomPlayer>{}, final  String? $type}): _players = players,$type = $type ?? 'sprint',super._();
  factory SprintRoom.fromJson(Map<String, dynamic> json) => _$SprintRoomFromJson(json);

@override final  String id;
@override final  String hostId;
@override final  String hostName;
@override final  GameMode mode;
@override final  String code;
@override@JsonKey() final  RoomVisibility visibility;
@override final  int maxPlayers;
@override final  int timerSeconds;
@override@JsonKey() final  String status;
@override final  int createdAt;
@override final  String? matchId;
/// Instante (ms epoch) en que el host perdió la conexión y la guardia
/// `onDisconnect` dejó la sala en `status == 'paused'`. `null` mientras el
/// host está conectado o la sala no está en pausa.
@override final  int? hostDisconnectedAt;
 final  Map<String, RoomPlayer> _players;
@override@JsonKey() Map<String, RoomPlayer> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SprintRoomCopyWith<SprintRoom> get copyWith => _$SprintRoomCopyWithImpl<SprintRoom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SprintRoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SprintRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.code, code) || other.code == code)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.timerSeconds, timerSeconds) || other.timerSeconds == timerSeconds)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&const DeepCollectionEquality().equals(other._players, _players));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,hostId,hostName,mode,code,visibility,maxPlayers,timerSeconds,status,createdAt,matchId,hostDisconnectedAt,const DeepCollectionEquality().hash(_players));

@override
String toString() {
  return 'Room.sprint(id: $id, hostId: $hostId, hostName: $hostName, mode: $mode, code: $code, visibility: $visibility, maxPlayers: $maxPlayers, timerSeconds: $timerSeconds, status: $status, createdAt: $createdAt, matchId: $matchId, hostDisconnectedAt: $hostDisconnectedAt, players: $players)';
}


}

/// @nodoc
abstract mixin class $SprintRoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory $SprintRoomCopyWith(SprintRoom value, $Res Function(SprintRoom) _then) = _$SprintRoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String hostId, String hostName, GameMode mode, String code, RoomVisibility visibility, int maxPlayers, int timerSeconds, String status, int createdAt, String? matchId, int? hostDisconnectedAt, Map<String, RoomPlayer> players
});




}
/// @nodoc
class _$SprintRoomCopyWithImpl<$Res>
    implements $SprintRoomCopyWith<$Res> {
  _$SprintRoomCopyWithImpl(this._self, this._then);

  final SprintRoom _self;
  final $Res Function(SprintRoom) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostId = null,Object? hostName = null,Object? mode = null,Object? code = null,Object? visibility = null,Object? maxPlayers = null,Object? timerSeconds = null,Object? status = null,Object? createdAt = null,Object? matchId = freezed,Object? hostDisconnectedAt = freezed,Object? players = null,}) {
  return _then(SprintRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RoomVisibility,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,timerSeconds: null == timerSeconds ? _self.timerSeconds : timerSeconds // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, RoomPlayer>,
  ));
}


}

/// @nodoc
@JsonSerializable()

class DuelRoom extends Room {
  const DuelRoom({required this.id, required this.hostId, required this.hostName, required this.mode, required this.code, this.visibility = RoomVisibility.public, required this.maxPlayers, required this.timerSeconds, this.status = 'lobby', required this.createdAt, this.matchId, this.hostDisconnectedAt, final  Map<String, RoomPlayer> players = const <String, RoomPlayer>{}, this.dictDirection = 'es-en', this.category = '', final  String? $type}): _players = players,$type = $type ?? 'duel',super._();
  factory DuelRoom.fromJson(Map<String, dynamic> json) => _$DuelRoomFromJson(json);

@override final  String id;
@override final  String hostId;
@override final  String hostName;
@override final  GameMode mode;
@override final  String code;
@override@JsonKey() final  RoomVisibility visibility;
@override final  int maxPlayers;
@override final  int timerSeconds;
@override@JsonKey() final  String status;
@override final  int createdAt;
@override final  String? matchId;
@override final  int? hostDisconnectedAt;
 final  Map<String, RoomPlayer> _players;
@override@JsonKey() Map<String, RoomPlayer> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}

/// Dirección del diccionario del modo Duelo (clave estable: `es-en`/`en-es`).
@JsonKey() final  String dictDirection;
/// Categoría del diccionario elegida por el host (`''` = todas).
@JsonKey() final  String category;

@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuelRoomCopyWith<DuelRoom> get copyWith => _$DuelRoomCopyWithImpl<DuelRoom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuelRoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuelRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.code, code) || other.code == code)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.timerSeconds, timerSeconds) || other.timerSeconds == timerSeconds)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.dictDirection, dictDirection) || other.dictDirection == dictDirection)&&(identical(other.category, category) || other.category == category));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,hostId,hostName,mode,code,visibility,maxPlayers,timerSeconds,status,createdAt,matchId,hostDisconnectedAt,const DeepCollectionEquality().hash(_players),dictDirection,category);

@override
String toString() {
  return 'Room.duel(id: $id, hostId: $hostId, hostName: $hostName, mode: $mode, code: $code, visibility: $visibility, maxPlayers: $maxPlayers, timerSeconds: $timerSeconds, status: $status, createdAt: $createdAt, matchId: $matchId, hostDisconnectedAt: $hostDisconnectedAt, players: $players, dictDirection: $dictDirection, category: $category)';
}


}

/// @nodoc
abstract mixin class $DuelRoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory $DuelRoomCopyWith(DuelRoom value, $Res Function(DuelRoom) _then) = _$DuelRoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String hostId, String hostName, GameMode mode, String code, RoomVisibility visibility, int maxPlayers, int timerSeconds, String status, int createdAt, String? matchId, int? hostDisconnectedAt, Map<String, RoomPlayer> players, String dictDirection, String category
});




}
/// @nodoc
class _$DuelRoomCopyWithImpl<$Res>
    implements $DuelRoomCopyWith<$Res> {
  _$DuelRoomCopyWithImpl(this._self, this._then);

  final DuelRoom _self;
  final $Res Function(DuelRoom) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostId = null,Object? hostName = null,Object? mode = null,Object? code = null,Object? visibility = null,Object? maxPlayers = null,Object? timerSeconds = null,Object? status = null,Object? createdAt = null,Object? matchId = freezed,Object? hostDisconnectedAt = freezed,Object? players = null,Object? dictDirection = null,Object? category = null,}) {
  return _then(DuelRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RoomVisibility,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,timerSeconds: null == timerSeconds ? _self.timerSeconds : timerSeconds // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, RoomPlayer>,dictDirection: null == dictDirection ? _self.dictDirection : dictDirection // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
@JsonSerializable()

class BastaRoom extends Room {
  const BastaRoom({required this.id, required this.hostId, required this.hostName, required this.mode, required this.code, this.visibility = RoomVisibility.public, required this.maxPlayers, required this.timerSeconds, this.status = 'lobby', required this.createdAt, this.matchId, this.hostDisconnectedAt, final  Map<String, RoomPlayer> players = const <String, RoomPlayer>{}, this.rounds = 5, final  List<String> categories = const <String>[], final  String? $type}): _players = players,_categories = categories,$type = $type ?? 'basta',super._();
  factory BastaRoom.fromJson(Map<String, dynamic> json) => _$BastaRoomFromJson(json);

@override final  String id;
@override final  String hostId;
@override final  String hostName;
@override final  GameMode mode;
@override final  String code;
@override@JsonKey() final  RoomVisibility visibility;
@override final  int maxPlayers;
@override final  int timerSeconds;
@override@JsonKey() final  String status;
@override final  int createdAt;
@override final  String? matchId;
@override final  int? hostDisconnectedAt;
 final  Map<String, RoomPlayer> _players;
@override@JsonKey() Map<String, RoomPlayer> get players {
  if (_players is EqualUnmodifiableMapView) return _players;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_players);
}

/// Número de rondas de la partida.
@JsonKey() final  int rounds;
/// Categorías de la ronda de basta (las fija el host al crear la sala).
 final  List<String> _categories;
/// Categorías de la ronda de basta (las fija el host al crear la sala).
@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


@JsonKey(name: 'runtimeType')
final String $type;


/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BastaRoomCopyWith<BastaRoom> get copyWith => _$BastaRoomCopyWithImpl<BastaRoom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BastaRoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BastaRoom&&(identical(other.id, id) || other.id == id)&&(identical(other.hostId, hostId) || other.hostId == hostId)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.code, code) || other.code == code)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.maxPlayers, maxPlayers) || other.maxPlayers == maxPlayers)&&(identical(other.timerSeconds, timerSeconds) || other.timerSeconds == timerSeconds)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.hostDisconnectedAt, hostDisconnectedAt) || other.hostDisconnectedAt == hostDisconnectedAt)&&const DeepCollectionEquality().equals(other._players, _players)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&const DeepCollectionEquality().equals(other._categories, _categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,hostId,hostName,mode,code,visibility,maxPlayers,timerSeconds,status,createdAt,matchId,hostDisconnectedAt,const DeepCollectionEquality().hash(_players),rounds,const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'Room.basta(id: $id, hostId: $hostId, hostName: $hostName, mode: $mode, code: $code, visibility: $visibility, maxPlayers: $maxPlayers, timerSeconds: $timerSeconds, status: $status, createdAt: $createdAt, matchId: $matchId, hostDisconnectedAt: $hostDisconnectedAt, players: $players, rounds: $rounds, categories: $categories)';
}


}

/// @nodoc
abstract mixin class $BastaRoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory $BastaRoomCopyWith(BastaRoom value, $Res Function(BastaRoom) _then) = _$BastaRoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String hostId, String hostName, GameMode mode, String code, RoomVisibility visibility, int maxPlayers, int timerSeconds, String status, int createdAt, String? matchId, int? hostDisconnectedAt, Map<String, RoomPlayer> players, int rounds, List<String> categories
});




}
/// @nodoc
class _$BastaRoomCopyWithImpl<$Res>
    implements $BastaRoomCopyWith<$Res> {
  _$BastaRoomCopyWithImpl(this._self, this._then);

  final BastaRoom _self;
  final $Res Function(BastaRoom) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostId = null,Object? hostName = null,Object? mode = null,Object? code = null,Object? visibility = null,Object? maxPlayers = null,Object? timerSeconds = null,Object? status = null,Object? createdAt = null,Object? matchId = freezed,Object? hostDisconnectedAt = freezed,Object? players = null,Object? rounds = null,Object? categories = null,}) {
  return _then(BastaRoom(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostId: null == hostId ? _self.hostId : hostId // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as GameMode,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as RoomVisibility,maxPlayers: null == maxPlayers ? _self.maxPlayers : maxPlayers // ignore: cast_nullable_to_non_nullable
as int,timerSeconds: null == timerSeconds ? _self.timerSeconds : timerSeconds // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as int,matchId: freezed == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String?,hostDisconnectedAt: freezed == hostDisconnectedAt ? _self.hostDisconnectedAt : hostDisconnectedAt // ignore: cast_nullable_to_non_nullable
as int?,players: null == players ? _self._players : players // ignore: cast_nullable_to_non_nullable
as Map<String, RoomPlayer>,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
