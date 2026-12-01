import 'darwin_network_speed_service.dart';

final class IOSNetworkSpeedService extends DarwinNetworkSpeedService {
  IOSNetworkSpeedService({super.api}) : super(onlyUp: false);
}
