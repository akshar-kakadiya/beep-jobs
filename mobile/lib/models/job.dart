/// Experience level bucket derived from a job's `experience` string.
enum ExperienceTier {
  fresher,
  internship,
  entryLevel,
  experienced,
}

/// Represents a single job posting returned by `GET /jobs`.
class Job {
  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.city,
    required this.experience,
    required this.postedOn,
    required this.url,
  });

  final String id;
  final String title;
  final String company;
  final String city;
  final String experience;
  final String postedOn;
  final String url;

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: (json['id'] ?? '').toString().trim(),
      title: (json['title'] ?? '').toString().trim(),
      company: (json['company'] ?? '').toString().trim(),
      city: (json['city'] ?? '').toString().trim(),
      experience: (json['experience'] ?? '').toString().trim(),
      postedOn: (json['posted_on'] ?? '').toString().trim(),
      url: (json['url'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company': company,
      'city': city,
      'experience': experience,
      'posted_on': postedOn,
      'url': url,
    };
  }

  /// Classifies the job's experience text consistently with `jobfeed/feed.py`.
  ExperienceTier get experienceTier {
    final normalized = experience.toLowerCase();
    if (normalized.contains('intern')) {
      return ExperienceTier.internship;
    }
    if (normalized.contains('fresher')) {
      return ExperienceTier.fresher;
    }
    final matches = RegExp(r'\d+(?:\.\d+)?').allMatches(normalized);
    final values = matches
        .map((m) => double.tryParse(m.group(0)!))
        .whereType<double>()
        .toList();
    if (values.isEmpty) {
      return ExperienceTier.experienced;
    }
    values.sort();
    final lowest = values.first;
    if (lowest == 0) {
      return ExperienceTier.fresher;
    }
    if (lowest <= 1) {
      return ExperienceTier.entryLevel;
    }
    return ExperienceTier.experienced;
  }

  bool get isFresherFriendly => experienceTier != ExperienceTier.experienced;

  bool get isRemote => city.toLowerCase() == 'remote';

  DateTime? get postedDate => DateTime.tryParse(postedOn);

  /// Formats `YYYY-MM-DD` as e.g. `30 Nov 2026`.
  String get formattedPostedDate {
    final date = postedDate;
    if (date == null) return postedOn;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[date.month - 1];
    return '${date.day} $month ${date.year}';
  }

  /// Returns up to 2 uppercase initials for the company avatar.
  String get companyInitials {
    final parts = company
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Job &&
        other.id == id &&
        other.title == title &&
        other.company == company &&
        other.city == city;
  }

  @override
  int get hashCode => Object.hash(id, title, company, city);
}
