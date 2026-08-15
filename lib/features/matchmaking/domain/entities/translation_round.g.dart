// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'translation_round.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TranslationRound _$TranslationRoundFromJson(Map<String, dynamic> json) =>
    _TranslationRound(
      prompt: json['prompt'] as String,
      answers:
          (json['answers'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      category: json['category'] as String? ?? '',
    );

Map<String, dynamic> _$TranslationRoundToJson(_TranslationRound instance) =>
    <String, dynamic>{
      'prompt': instance.prompt,
      'answers': instance.answers,
      'category': instance.category,
    };
