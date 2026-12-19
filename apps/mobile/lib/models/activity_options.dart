enum ActivityStatus {
  pending('Pending', 'pending'),
  inProgress('In progress', 'in_progress'),
  completed('Completed', 'completed');

  const ActivityStatus(this.label, this.value);

  factory ActivityStatus.from(String value) =>
      values.firstWhere((status) => status.value == value);

  final String label;

  /// What the API uses.
  final String value;
}

enum ActivityPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const ActivityPriority(this.label);

  final String label;
}

enum MeetingVenue {
  clientLocation('Client location', 'client_location'),
  inOffice('In office', 'in_office'),
  online('Online', 'online');

  const MeetingVenue(this.label, this.value);

  factory MeetingVenue.from(String value) =>
      values.firstWhere((venue) => venue.value == value);

  final String label;

  /// What the API uses.
  final String value;
}
