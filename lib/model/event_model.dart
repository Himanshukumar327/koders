class EventModel {
  final String id;
  final String title;
  final DateTime date;
  final String location;
  final String description;
  final int capacity; // ✅ Now it's int
  final String imageUrl;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.description,
    required this.capacity,
    required this.imageUrl,
  });

  factory EventModel.fromMap(Map<String, dynamic> data, String id) {
    return EventModel(
      id: id,
      title: data['title'],
      date: DateTime.parse(data['date']),
      location: data['location'],
      description: data['description'],
      capacity: data['capacity'] is int ? data['capacity'] : int.parse(data['capacity'].toString()),
      imageUrl: data['imageUrl'],
    );
  }

  String get status {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    if (d.isAfter(today)) return "Upcoming";
    if (d.isAtSameMomentAs(today)) return "Ongoing";
    return "Completed";
  }

  @override
  String toString() {
    return 'EventModel(title: $title, date: $date, location: $location, capacity: $capacity)';
  }
}
