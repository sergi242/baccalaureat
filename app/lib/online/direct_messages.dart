import 'models.dart';

/// A private message between two friends: text, a voice note, or both.
class DirectMessage {
  DirectMessage.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      senderId = j['sender_id'] as int,
      recipientId = j['recipient_id'] as int,
      body = j['body'] as String?,
      audioSeconds = int.tryParse('${(j['audio'] as Map?)?['seconds'] ?? ''}'),
      hasAudio = j['audio'] != null,
      read = j['read'] as bool? ?? false,
      at = DateTime.tryParse(j['at'] as String? ?? '')?.toLocal();

  final int id;
  final int senderId;
  final int recipientId;
  final String? body;
  final bool hasAudio;
  final int? audioSeconds;
  final bool read;
  final DateTime? at;
}

class Conversation {
  Conversation.fromJson(Map<String, dynamic> j)
    : user = OnlineUser.fromJson(j['user'] as Map<String, dynamic>),
      last = DirectMessage.fromJson(j['last'] as Map<String, dynamic>),
      unread = j['unread'] as int? ?? 0;

  final OnlineUser user;
  final DirectMessage last;
  final int unread;
}

/// Results against one player.
class Rival {
  Rival.fromJson(Map<String, dynamic> j)
    : user = OnlineUser.fromJson(j['user'] as Map<String, dynamic>),
      games = j['games'] as int? ?? 0,
      wins = j['wins'] as int? ?? 0,
      losses = j['losses'] as int? ?? 0;

  final OnlineUser user;
  final int games;
  final int wins;
  final int losses;
}
