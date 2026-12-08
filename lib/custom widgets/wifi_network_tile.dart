import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:moni_on_robot_display/app_colors.dart';
import 'package:moni_on_robot_display/custom widgets/signal_bars.dart';
import 'package:moni_on_robot_display/models/wifi_network.dart';

/// One row of the network list: name, lock and signal strength. With no
/// [network] it is the "Other network..." row.
class WifiNetworkTile extends StatelessWidget {
  final WifiNetwork? network;
  final VoidCallback onTap;

  const WifiNetworkTile({super.key, this.network, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final WifiNetwork? item = network;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderGrey, width: 2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                item?.ssid ?? 'Other network...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 30,
                  fontWeight: item == null ? FontWeight.w300 : FontWeight.w500,
                  color: AppColors.black,
                ),
              ),
            ),
            if (item != null) ...[
              if (item.lock)
                const Padding(
                  padding: EdgeInsets.only(right: 20),
                  child: Icon(
                    Icons.lock_outline,
                    size: 30,
                    color: AppColors.textDark,
                  ),
                ),
              SignalBars(bars: item.bars),
            ],
          ],
        ),
      ),
    );
  }
}
