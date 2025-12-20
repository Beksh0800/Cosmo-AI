class Satellite {
  final String name;
  final String noradId;
  final String description;

  Satellite({
    required this.name,
    required this.noradId,
    required this.description,
  });

  static List<Satellite> getDefaultSatellites() {
    return [
      Satellite(
        name: 'ISS',
        noradId: '25544',
        description: 'International Space Station',
      ),
      Satellite(
        name: 'Hubble',
        noradId: '20580',
        description: 'Hubble Space Telescope',
      ),
      Satellite(
        name: 'NOAA-19',
        noradId: '33591',
        description: 'NOAA Weather Satellite',
      ),
      Satellite(
        name: 'Terra',
        noradId: '25994',
        description: 'Earth Observation Satellite',
      ),
      Satellite(
        name: 'Sentinel-2A',
        noradId: '40697',
        description: 'Earth Observation Satellite',
      ),
    ];
  }
}
