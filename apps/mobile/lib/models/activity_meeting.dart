part of 'client_activity.dart';

/// A meeting from [date] and [time] to [endDate] and [endTime]. An online
/// one has a Google Meet [meetLink], which the server makes and keeps.
class ActivityMeeting extends ClientActivity {
  const ActivityMeeting({
    required super.id,
    required super.projectId,
    required super.title,
    required super.description,
    required super.status,
    required super.date,
    required super.time,
    super.isFromClient,
    required this.endDate,
    required this.endTime,
    required this.venue,
    this.meetLink,
  });

  ActivityMeeting.fromJson(Map<String, dynamic> json)
    : endDate = DateTime.parse(json['to_date'] as String),
      endTime = json['to_time'] as String,
      venue = MeetingVenue.from(json['venue'] as String),
      meetLink = json['meet_link'] as String?,
      super._fromJson(json, 'from');

  final DateTime endDate;
  final String endTime;
  final MeetingVenue venue;
  final String? meetLink;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'from_date': DateFormatters.isoDate(date),
    'from_time': time,
    'to_date': DateFormatters.isoDate(endDate),
    'to_time': endTime,
    'venue': venue.value,
  };
}
