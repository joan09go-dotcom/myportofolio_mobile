import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.institution,
    required this.location,
    required this.startYear,
    this.id,
    this.degree = '',
    this.faculty = '',
    this.endYear,
    this.yearDisplay = '',
    this.isOngoing = false,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);


  @JsonKey(includeToJson: false)
  final String? id;

  final String institution;

  @JsonKey(defaultValue: '')
  final String degree;

  @JsonKey(defaultValue: '')
  final String faculty;
  final String location;
  final int startYear;

  final int? endYear;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String yearDisplay;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}