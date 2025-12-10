import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class CompetitionNotifier extends ChangeNotifier {
  final PusherChannelsFlutter _pusher = PusherChannelsFlutter();
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  Future<void> initPusher() async {
    try {
      await _pusher.init(
        apiKey: "f9eb904ce8959d4e7736",
        cluster: "ap2",
        onError: (String message, int? code, dynamic e) {
          if (kDebugMode) {
            print("Pusher error: $message ($code) $e");
          }
        },
        onEvent: (PusherEvent event) {
          if (kDebugMode) {
            print(" Event received: ${event.channelName} - ${event.eventName}");
            print("Data: ${event.data}");
          }

  
          if (event.eventName == "new_competition") {
            print(" New competition event: ${event.data}");
            notifyListeners();
          }
        },
      );

      await _pusher.connect();

      await _pusher.subscribe(channelName: "competition_channel");

      _isConnected = true;
      notifyListeners();

    } catch (e, s) {
      if (kDebugMode) {
        print(" Failed to init Pusher: $e");
        print(s);
      }
    }
  }

  Future<void> disposePusher() async {
    try {
      await _pusher.unsubscribe(channelName: "competition_channel");
      await _pusher.disconnect();
    } catch (e) {
      if (kDebugMode) {
        print("Error disconnecting Pusher: $e");
      }
    }
  }
}
