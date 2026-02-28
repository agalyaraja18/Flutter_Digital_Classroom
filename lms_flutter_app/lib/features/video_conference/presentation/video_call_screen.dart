import 'package:flutter/material.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoCallScreen extends StatelessWidget {
  final String roomName;
  final String userName;

  const VideoCallScreen({
    super.key,
    required this.roomName,
    required this.userName,
  });

  void _joinMeeting() async {
    debugPrint("Attempting to join Jitsi meeting: $roomName");
    try {
      var jitsiMeet = JitsiMeet();
      var options = JitsiMeetConferenceOptions(
        serverURL: "https://meet.jit.si",
        room: roomName,
        configOverrides: {
          "startWithAudioMuted": false,
          "startWithVideoMuted": false,
          "subject": "LMS Live Class",
        },
        featureFlags: {
          "unsaferoomwarning.enabled": false,
          "welcomePage.enabled": false,
        },
        userInfo: JitsiMeetUserInfo(
          displayName: userName,
        ),
      );
      
      await jitsiMeet.join(options);
      debugPrint("Jitsi join command sent successfully");
    } catch (e) {
      debugPrint("Error joining Jitsi meeting: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // We launch the meeting immediately when this screen is pushed,
    // or we could show a "Prepare" screen.
    // Let's show a prepare screen with a join button.
    return Scaffold(
      appBar: AppBar(title: const Text('Video Call')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.video_call, size: 100, color: Colors.blue),
            const SizedBox(height: 20),
            Text(
              'Joining Room: $roomName',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('as $userName'),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Meeting'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              onPressed: () {
                _joinMeeting();
              },
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                final url = Uri.parse("https://meet.jit.si/$roomName");
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Problem joining? Open in Browser Tab'),
            ),
          ],
        ),
      ),
    );
  }
}
