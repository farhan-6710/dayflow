import 'package:dayflow/models/reference_link.dart';

/// Dummy reference links kept with projects.
abstract final class DummyLinks {
  static const all = [
    ReferenceLink(
      id: 'l1',
      projectId: 'p2',
      url: 'https://eatrite.com',
      label: 'Live site',
    ),
    ReferenceLink(
      id: 'l2',
      projectId: 'p2',
      url: 'https://docs.google.com/document/d/eat-rite-brief',
      label: 'Upkeep brief',
    ),
    ReferenceLink(id: 'l3', projectId: 'p3', url: 'https://hotelsaptagiri.in'),
    ReferenceLink(
      id: 'l4',
      projectId: 'p1',
      url: 'https://github.com/farhan-6710/dayflow/issues',
      label: 'Bug tracker',
    ),
    ReferenceLink(
      id: 'l5',
      projectId: 'p10',
      url: 'mailto:office@brightsidedental.com',
      label: 'Email the clinic',
    ),
  ];
}
