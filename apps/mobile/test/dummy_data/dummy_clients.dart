import 'package:dayflow/models/client.dart';

/// Dummy clients. One is inactive for the status filters; some have signed
/// in to the client portal and some have extra contact details.
abstract final class DummyClients {
  static const all = [
    Client(
      id: 'c1',
      company: 'Almo Laminates',
      contact: 'Customer Care',
      email: 'info@almolaminates.com',
      mobile: '+91 98200 11223',
      website: 'https://almolaminates.com',
      hasSignedIn: true,
    ),
    Client(
      id: 'c2',
      company: 'Eat Rite',
      contact: 'Mukta',
      email: 'info@eatrite.com',
      mobile: '+91 99300 44556',
      secondaryContact: 'Rohan (accounts)',
      secondaryNumber: '+91 99300 44557',
      website: 'https://eatrite.com',
      hasSignedIn: true,
    ),
    Client(
      id: 'c3',
      company: 'Hotel Saptagiri',
      contact: 'Reservations Desk',
      email: 'info@hotelsaptagiri.in',
      mobile: '+91 80 4123 9876',
      website: 'https://hotelsaptagiri.in',
    ),
    Client(
      id: 'c4',
      company: 'Infinity Construction NYC',
      contact: 'Brooklyn Office',
      email: 'info@infinitynyc.com',
    ),
    Client(
      id: 'c5',
      company: 'Mantoor Group',
      contact: 'Sales Team',
      email: 'info@mantoorgroup.com',
    ),
    Client(
      id: 'c6',
      company: 'Nick Roofing',
      contact: 'Nick Alvarez',
      email: 'hello@nickroofing.com',
    ),
    Client(
      id: 'c7',
      company: 'Yash Computers',
      contact: 'Yash Patel',
      email: 'sales@yashcomputers.in',
    ),
    Client(
      id: 'c8',
      company: 'Green Leaf Cafe',
      contact: 'Front Counter',
      email: 'hello@greenleafcafe.com',
    ),
    Client(
      id: 'c9',
      company: 'Brightside Dental',
      contact: 'Clinic Manager',
      email: 'office@brightsidedental.com',
    ),
    Client(
      id: 'c10',
      company: 'Harbor Fitness',
      contact: 'Membership Desk',
      email: 'team@harborfitness.com',
    ),
    Client(
      id: 'c11',
      company: 'Testing Company',
      contact: 'QA Team',
      email: 'qa@testingcompany.com',
      isActive: false,
    ),
  ];
}
