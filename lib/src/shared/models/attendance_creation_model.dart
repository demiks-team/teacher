import 'dart:convert';

import 'package:teacher/src/shared/models/chapter_model.dart';
import 'package:teacher/src/shared/models/topic_model.dart';

import 'attendance_model.dart';

List<AttendanceCreationModel> dataFromJson(String str) =>
    List<AttendanceCreationModel>.from(
      json.decode(str).map((x) => AttendanceCreationModel.fromJson(x)),
    );
String dataToJson(List<AttendanceCreationModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class AttendanceCreationModel {
  AttendanceCreationModel({
    this.groupSessionId,
    this.chapterId,
    this.chapter,
    this.notes,
    this.attendances,
    this.topicIds,
    this.topics,
    this.absenceReasons,
    this.fundedGroupEnrollmentIds,
  });

  int? groupSessionId;
  int? chapterId;
  ChapterModel? chapter;
  String? notes;
  List<AttendanceModel>? attendances;
  List<int>? topicIds;
  List<TopicModel>? topics;
  // Funded classes only (output): the absence reasons to offer and the rows they apply to.
  List<FundingAbsenceReason>? absenceReasons;
  List<int>? fundedGroupEnrollmentIds;
  // Output: offer the "Homework" step after saving (homework allowed for this
  // teacher and class, first attendance of the session only).
  bool canAddHomework = false;
  int? sessionNumber;

  factory AttendanceCreationModel.fromJson(Map<String, dynamic> json) =>
      AttendanceCreationModel(
        groupSessionId: json["groupSessionId"],
        chapterId: json["chapterId"],
        chapter: json["chapter"] != null
            ? ChapterModel.fromJson(json["chapter"])
            : null,
        notes: json["notes"],
        attendances: json["attendances"] != null
            ? (json["attendances"] as List)
                  .map((dynamic item) => AttendanceModel.fromJson(item))
                  .toList()
            : null,
        topicIds: json["topicIds"] != null
            ? List<int>.from(json["topicIds"])
            : null,
        topics: json["topics"] != null
            ? (json["topics"] as List)
                  .map((item) => TopicModel.fromJson(item))
                  .toList()
            : null,
        absenceReasons: json["absenceReasons"] != null
            ? (json["absenceReasons"] as List)
                  .map((item) => FundingAbsenceReason.fromJson(item))
                  .toList()
            : null,
        fundedGroupEnrollmentIds: json["fundedGroupEnrollmentIds"] != null
            ? List<int>.from(json["fundedGroupEnrollmentIds"])
            : null,
      )
        ..canAddHomework = json["canAddHomework"] == true
        ..sessionNumber = json["sessionNumber"];
  Map<String, dynamic> toJson() {
    List<Map<String, dynamic>> attendancesJsonList =
        attendances?.map((attendance) => attendance.toJson()).toList() ?? [];

    return {
      "groupSessionId": groupSessionId,
      "chapterId": chapterId,
      "chapter": chapter?.toJson(),
      "notes": notes,
      'attendances': attendancesJsonList,
      'topicIds': topicIds,
      'absenceReasons': absenceReasons?.map((r) => r.toJson()).toList(),
      'fundedGroupEnrollmentIds': fundedGroupEnrollmentIds,
    };
  }
}

/// A reason a funded class's programme offers for an absence (code stored on the attendance).
class FundingAbsenceReason {
  FundingAbsenceReason({required this.code, this.labelKey});

  String code;
  String? labelKey;

  factory FundingAbsenceReason.fromJson(Map<String, dynamic> json) =>
      FundingAbsenceReason(code: json["code"], labelKey: json["labelKey"]);

  Map<String, dynamic> toJson() => {"code": code, "labelKey": labelKey};
}
