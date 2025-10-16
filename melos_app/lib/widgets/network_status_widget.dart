import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/connectivity_service.dart';
import '../services/offline_data_manager.dart';
import '../utils/constants.dart';

/// Widget that displays network status and data freshness information
class NetworkStatusWidget extends StatelessWidget {
  final bool showWhenOnline;
  final EdgeInsetsGeometry? padding;

  const NetworkStatusWidget({
    super.key,
    this.showWhenOnline = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityService>(
      builder: (context, connectivityService, child) {
        if (connectivityService.isOnline && !showWhenOnline) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          padding: padding ?? const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingM,
            vertical: AppConstants.paddingS,
          ),
          color: _getStatusColor(connectivityService.networkStatus),
          child: Row(
            children: [
              Icon(
                _getStatusIcon(connectivityService.networkStatus),
                color: Colors.white,
                size: AppConstants.iconS,
              ),
              const SizedBox(width: AppConstants.paddingS),
              Expanded(
                child: Text(
                  _getStatusMessage(connectivityService.networkStatus),
                  style: AppConstants.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (connectivityService.isOffline)
                TextButton(
                  onPressed: () => _showOfflineDialog(context),
                  child: Text(
                    'Info',
                    style: AppConstants.bodySmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.online:
        return AppConstants.successColor;
      case NetworkStatus.offline:
        return AppConstants.errorColor;
      case NetworkStatus.unknown:
        return AppConstants.warningColor;
    }
  }

  IconData _getStatusIcon(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.online:
        return Icons.wifi;
      case NetworkStatus.offline:
        return Icons.wifi_off;
      case NetworkStatus.unknown:
        return Icons.signal_wifi_statusbar_null;
    }
  }

  String _getStatusMessage(NetworkStatus status) {
    switch (status) {
      case NetworkStatus.online:
        return 'Connected - Live data';
      case NetworkStatus.offline:
        return 'Offline - Showing cached data';
      case NetworkStatus.unknown:
        return 'Connection status unknown';
    }
  }

  void _showOfflineDialog(BuildContext context) {
    final offlineManager = OfflineDataManager();
    final cacheInfo = offlineManager.getCacheInfo();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Offline Mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You\'re currently offline. The app is showing cached data from your last session.',
            ),
            const SizedBox(height: AppConstants.paddingM),
            if (cacheInfo['lastSyncTime'] != null) ...[
              Text(
                'Last updated: ${_formatLastSync(cacheInfo['lastSyncTime'])}',
                style: AppConstants.caption,
              ),
              const SizedBox(height: AppConstants.paddingS),
            ],
            Text(
              'Available offline data:',
              style: AppConstants.label,
            ),
            const SizedBox(height: AppConstants.paddingS),
            _buildCacheStatusItem('Users', cacheInfo['hasUsers'] == true),
            _buildCacheStatusItem('Communities', cacheInfo['hasCommunities'] == true),
            _buildCacheStatusItem('Music Profiles', cacheInfo['hasMusicProfiles'] == true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildCacheStatusItem(String label, bool isAvailable) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isAvailable ? Icons.check_circle : Icons.cancel,
            size: AppConstants.iconS,
            color: isAvailable ? AppConstants.successColor : AppConstants.errorColor,
          ),
          const SizedBox(width: AppConstants.paddingS),
          Text(
            label,
            style: AppConstants.bodySmall,
          ),
        ],
      ),
    );
  }

  String _formatLastSync(String? lastSyncTime) {
    if (lastSyncTime == null) return 'Never';
    
    try {
      final syncTime = DateTime.parse(lastSyncTime);
      final now = DateTime.now();
      final difference = now.difference(syncTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inHours < 1) {
        return '${difference.inMinutes} minutes ago';
      } else if (difference.inDays < 1) {
        return '${difference.inHours} hours ago';
      } else {
        return '${difference.inDays} days ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }
}

/// Compact network status indicator for app bars
class NetworkStatusIndicator extends StatelessWidget {
  const NetworkStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityService>(
      builder: (context, connectivityService, child) {
        if (connectivityService.isOnline) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingS,
            vertical: AppConstants.paddingXS,
          ),
          decoration: BoxDecoration(
            color: AppConstants.errorColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off,
                color: Colors.white,
                size: 12,
              ),
              const SizedBox(width: 4),
              Text(
                'Offline',
                style: AppConstants.bodySmall.copyWith(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Pull-to-refresh widget that handles offline scenarios
class OfflineAwarePullToRefresh extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final String offlineMessage;

  const OfflineAwarePullToRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
    this.offlineMessage = 'Cannot refresh while offline',
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityService>(
      builder: (context, connectivityService, _) {
        return RefreshIndicator(
          onRefresh: () async {
            if (connectivityService.isOffline) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(offlineMessage),
                  backgroundColor: AppConstants.warningColor,
                ),
              );
              return;
            }
            await onRefresh();
          },
          color: AppConstants.primaryPurple,
          child: child,
        );
      },
    );
  }
}