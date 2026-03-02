import 'package:peer_support_mlmv/pages/forum/model/content.dart';

String timeAgo(DateTime dateTime, {ContentType? contentType}) {
  final difference = DateTime.now().difference(dateTime);

  // Choose the appropriate format
  return contentType == ContentType.post
      ? _postTimeAgo(difference)
      : _compactTimeAgo(difference);
}

// Compact format for responses: "3d ago", "3mo ago", "3y ago"
String _compactTimeAgo(Duration difference) {
  // Years
  if (difference.inDays >= 365) {
    final years = (difference.inDays / 365).floor();
    return '${years}y ago';
  }
  // Months
  else if (difference.inDays >= 30) {
    final months = (difference.inDays / 30).floor();
    return '${months}mo ago';
  }
  // Days
  else if (difference.inDays >= 1) {
    return '${difference.inDays}d ago';
  }
  // Hours
  else if (difference.inHours >= 1) {
    return '${difference.inHours}h ago';
  }
  // Minutes
  else if (difference.inMinutes >= 1) {
    return '${difference.inMinutes}m ago';
  }
  // Seconds
  else if (difference.inSeconds >= 5) {
    return '${difference.inSeconds}s ago';
  }
  // Just now
  else {
    return 'now';
  }
}

// More verbose format for posts: "3 days ago", "3 mo. ago", "3 yr. ago"
String _postTimeAgo(Duration difference) {
  // Years
  if (difference.inDays >= 365) {
    final years = (difference.inDays / 365).floor();
    return '$years yr. ago';
  }
  // Months
  else if (difference.inDays >= 30) {
    final months = (difference.inDays / 30).floor();
    return '$months mo. ago';
  }
  // Days
  else if (difference.inDays >= 1) {
    final days = difference.inDays;
    return '$days day${days != 1 ? 's' : ''} ago';
  }
  // Hours
  else if (difference.inHours >= 1) {
    final hours = difference.inHours;
    return '$hours hr. ago';
  }
  // Minutes
  else if (difference.inMinutes >= 1) {
    final minutes = difference.inMinutes;
    return '$minutes min. ago';
  }
  // Seconds
  else if (difference.inSeconds >= 5) {
    return '${difference.inSeconds} sec. ago';
  }
  // Just now
  else {
    return 'just now';
  }
}
