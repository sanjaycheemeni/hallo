// All connection-path settings live here. To add a TURN relay later,
// add one more entry to 'iceServers' and nothing else changes.
const Map<String, dynamic> iceConfig = {
  'iceServers': [
    {'urls': 'stun:stun.l.google.com:19302'},
  ],
  'sdpSemantics': 'unified-plan',
};