import 'package:draft_ono_app/music.dart';
import 'package:flutter/material.dart';
import 'dart:collection';
class MusicButton extends StatelessWidget{

  final void Function() _musicFunctionality;
  final DraftMusic? music;

  const MusicButton({super.key, 
  required this._musicFunctionality,
  required this.music});

  @override
  Widget build(BuildContext context) {
    return TextButton(
          key: const Key('MusicButton'),
          onPressed: _musicFunctionality,
          child: Text(music!.isPlaying ? 'Pause Music' : 'Play Music'),
        );
  }
}