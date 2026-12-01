import 'darwin_network_speed_service.dart';

final class MacOSNetworkSpeedService extends DarwinNetworkSpeedService {
  MacOSNetworkSpeedService({super.api}) : super(onlyUp: true);
}
