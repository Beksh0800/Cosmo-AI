class SpaceObject {
  final String name;
  final String noradId;
  final String line1;
  final String line2;
  final ObjectType type;

  SpaceObject({
    required this.name,
    required this.noradId,
    required this.line1,
    required this.line2,
    required this.type,
  });

  factory SpaceObject.fromTLE(String name, String line1, String line2, ObjectType type) {
    final noradId = line1.substring(2, 7).trim();
    return SpaceObject(
      name: name.trim(),
      noradId: noradId,
      line1: line1,
      line2: line2,
      type: type,
    );
  }
}

enum ObjectType {
  debris,
  rocketBody,
  inactiveSatellite,
  activeSatellite,
}
