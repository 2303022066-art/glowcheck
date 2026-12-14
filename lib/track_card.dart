import 'package:flutter/material.dart';
import 'data_tracks.dart';

// Rutin türü kartı: gerçek fotoğraf + koyu geçiş + ad; seçiliyse vurgulu çerçeve ve onay rozeti.
// Ayarlar'da (dikey, yan yana 3 kart) ve ilk girişte (geniş, alt alta) kullanılır.
class TrackPhotoCard extends StatelessWidget {
  final Track track;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final bool showDesc;

  const TrackPhotoCard({
    super.key,
    required this.track,
    required this.selected,
    required this.onTap,
    this.height = 150,
    this.showDesc = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? track.color : Colors.transparent, width: 3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(track.image, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      track.name,
                      maxLines: 2,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, height: 1.15),
                    ),
                    if (showDesc) ...[
                      const SizedBox(height: 2),
                      Text(track.desc, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ],
                ),
              ),
              if (selected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: track.color,
                    child: const Icon(Icons.check, size: 17, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
