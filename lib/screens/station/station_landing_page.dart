import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/services/station_service.dart';
import 'package:flutter_player/screens/station/station_library_page.dart';

class StationLandingPage extends StatelessWidget {
  StationLandingPage({
    super.key,
  });

  final StationService station = StationService();

  @override
  Widget build(BuildContext context) {
    return Center(
        child: StationLibraryPage()
    );
  }
}