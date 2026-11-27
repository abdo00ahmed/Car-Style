import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/firebase/customer_service_firebase.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';

@injectable
class MessagesFirebase {
  static CollectionReference<MessagesDto> _getCollectionMessages(
    String ticketId,
  ) {
    return CustomerServiceFirebase.getCollectionTickets()
        .doc(ticketId)
        .collection("messages")
        .withConverter(
          fromFirestore: (snapshot, _) =>
              MessagesDto.fromFirestore(snapshot.data()!),
          toFirestore: (message, _) => message.toFireStore(),
        );
  }

  Stream<ChattingNetworkResult<List<MessagesDto>>> fetchMessages(
    String ticketId,
  ) {
    try {
      return _getCollectionMessages(ticketId)
          .orderBy("sent_at", descending: false)
          .snapshots()
          .map(
            (snapshot) => ChattingSuccess(
              snapshot.docs.map((doc) => doc.data()).toList(),
            ),
          );
    } on Exception catch (e) {
      return Stream.value(ChattingError("Error fetching messages: $e"));
    }
  }

  Future<ChattingNetworkResult<bool>> sendMessage(
    String ticketId,
    MessagesDto message,
  ) async {
    try {
      final docRef = _getCollectionMessages(ticketId).doc();
      final messageWithId = message.copywith(id: docRef.id);
      await docRef.set(messageWithId);
      return ChattingSuccess(true);
    } catch (e) {
      print("Error sending message: $e");
      return ChattingError("Error sending message: $e");
    }
  }

  Future<ChattingNetworkResult<bool>> deleteMessage(MessagesDto message) async {
    try {
      await _getCollectionMessages(
        message.ticketId ?? '',
      ).doc(message.id ?? '').update({'isDeleted': true});
      return ChattingSuccess(true);
    } catch (e) {
      print("Error deleting message: $e");
      return ChattingError("Error deleting message: $e");
    }
  }

  Future<ChattingNetworkResult<bool>> updateMessageStatus(
    MessagesDto message,
    String status,
  ) async {
    try {
      await _getCollectionMessages(
        message.ticketId ?? '',
      ).doc(message.id ?? '').update({'status': status});
      return ChattingSuccess(true);
    } catch (e) {
      print("Error updating message status: $e");
      return ChattingError("Error updating message status: $e");
    }
  }
}
