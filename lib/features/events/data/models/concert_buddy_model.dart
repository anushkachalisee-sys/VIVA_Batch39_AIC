import 'package:viva/core/constants/app_assets.dart';

class ConcertInfoModel {
  final String id;
  final String name;
  final String date;
  final String time;
  final String venue;
  final String imageAsset;

  const ConcertInfoModel({
    required this.id,
    required this.name,
    required this.date,
    required this.time,
    required this.venue,
    required this.imageAsset,
  });
}

class AttendeeModel {
  final String id;
  final String name;
  final String location;
  final String avatarAsset;
  final String attendancePreference;
  final List<String> sharedArtists;
  final String about;
  final List<String> sharedMusicTaste;
  final ConcertInfoModel concert;
  bool isRequestSent;

  AttendeeModel({
    required this.id,
    required this.name,
    required this.location,
    required this.avatarAsset,
    required this.attendancePreference,
    required this.sharedArtists,
    required this.about,
    required this.sharedMusicTaste,
    required this.concert,
    this.isRequestSent = false,
  });
}

class MockConcertBuddyData {
  MockConcertBuddyData._();

  static const ConcertInfoModel defaultConcert = ConcertInfoModel(
    id: 'concert_1',
    name: 'Live in Kathmandu',
    date: 'Sat, 23 Jan',
    time: '7:00 PM',
    venue: 'Purple Haze, Thamel',
    imageAsset: AppAssets.lanaDelRey,
  );

  static const List<ConcertInfoModel> availableConcerts = [
    ConcertInfoModel(
      id: 'concert_1',
      name: 'Live in Kathmandu',
      date: 'Sat, 23 Jan',
      time: '7:00 PM',
      venue: 'Purple Haze, Thamel',
      imageAsset: AppAssets.lanaDelRey,
    ),
    ConcertInfoModel(
      id: 'concert_2',
      name: 'Indie Night Showcase',
      date: 'Sun, 24 Jan',
      time: '6:30 PM',
      venue: 'Club Deja Vu, Durbar Marg',
      imageAsset: AppAssets.danielCaesar,
    ),
    ConcertInfoModel(
      id: 'concert_3',
      name: 'Acoustic Vibes Session',
      date: 'Fri, 29 Jan',
      time: '5:00 PM',
      venue: 'Hymn Cafe, Jhamsikhel',
      imageAsset: AppAssets.sza,
    ),
  ];

  static List<AttendeeModel> getAttendeesForConcert(String concertId) {
    return [
      AttendeeModel(
        id: 'attendee_1',
        name: 'Maya Shrestha',
        location: 'Kathmandu',
        avatarAsset: AppAssets.lanaDelRey,
        attendancePreference: 'Going solo',
        sharedArtists: ['Bartika Eam Rai', 'The Local Train'],
        about: "I'm going solo and would love to grab a coffee before doors open. I'm usually near the front for the encore.",
        sharedMusicTaste: ['Bartika Eam Rai', 'The Local Train'],
        concert: defaultConcert,
      ),
      AttendeeModel(
        id: 'attendee_2',
        name: 'Kabir Nepal',
        location: 'Kathmandu',
        avatarAsset: AppAssets.danielCaesar,
        attendancePreference: 'Open to a pre-show meetup',
        sharedArtists: ['The Local Train'],
        about: "Big fan of indie rock and live jams. Looking forward to an amazing evening with fellow music lovers!",
        sharedMusicTaste: ['The Local Train', 'Sushant KC'],
        concert: defaultConcert,
      ),
      AttendeeModel(
        id: 'attendee_3',
        name: 'Rhea Das',
        location: 'Kathmandu',
        avatarAsset: AppAssets.arianaGrande,
        attendancePreference: 'Going with friends',
        sharedArtists: ['Bartika Eam Rai', 'Sushant KC'],
        about: "Going with a group of friends. Always down to meet new music enthusiasts and exchange playlists!",
        sharedMusicTaste: ['Bartika Eam Rai', 'SZA'],
        concert: defaultConcert,
      ),
    ];
  }
}
