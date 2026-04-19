// widgets/dialogs/room_status_dialog.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/room/update_room_status_provider.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../views/stay_view/stay_view_ui.dart';

class RoomStatusDialog extends StatefulWidget {
  final int roomId;
  final String roomNumber;
  final String currentStatus;

  const RoomStatusDialog({
    super.key,
    required this.roomId,
    required this.roomNumber,
    required this.currentStatus,
  });

  @override
  State<RoomStatusDialog> createState() => _RoomStatusDialogState();
}

class _RoomStatusDialogState extends State<RoomStatusDialog> {
  @override
  Widget build(BuildContext context) {
    return Consumer<UpdateRoomStatusProvider>(
      builder: (context, provider, child) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: _buildDialogContent(provider, context),
        );
      },
    );
  }

  Widget _buildDialogContent(
    UpdateRoomStatusProvider provider,
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 20),

          // Content
          _buildContent(provider),
          const SizedBox(height: 24),

          // Buttons
          if (!provider.isLoading) _buildActionButtons(provider, context),
          if (provider.isLoading) _buildLoadingIndicator(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.cleaning_services_outlined,
            color: Color(0xFFF59E0B),
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mark as Dirty',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[900],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Room ${widget.roomNumber}',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent(UpdateRoomStatusProvider provider) {
    if (provider.isLoading) {
      return const SizedBox();
    }

    if (provider.successMessage != null) {
      return _buildSuccessContent(provider);
    }

    if (provider.errorMessage != null) {
      return _buildErrorContent(provider);
    }

    return _buildConfirmationContent();
  }

  Widget _buildConfirmationContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Are you sure you want to mark this room as dirty?',
          style: TextStyle(fontSize: 16, color: Colors.grey[800], height: 1.4),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: const Color(0xFFF59E0B),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'This will update the room status and may affect housekeeping schedules.',
                  style: TextStyle(
                    fontSize: 12,
                    color: const Color(0xFFF59E0B),
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessContent(UpdateRoomStatusProvider provider) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF0EA5E9)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: const Color(0xFF0EA5E9),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  provider.successMessage ??
                      'Room status updated successfully!',
                  style: const TextStyle(
                    color: Color(0xFF0EA5E9),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorContent(UpdateRoomStatusProvider provider) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFEF4444)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: const Color(0xFFEF4444),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  provider.errorMessage ?? 'Failed to update room status.',
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    UpdateRoomStatusProvider provider,
    BuildContext context,
  ) {
    if (provider.successMessage != null || provider.errorMessage != null) {
      return _buildSingleButton(provider, context);
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(color: Colors.grey[300]!),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () => _markAsDirty(provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Mark Dirty',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSingleButton(
    UpdateRoomStatusProvider provider,
    BuildContext context,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          if (provider.successMessage != null) {
            // Refresh room data or navigate back
            Navigator.pop(context, true); // Return success flag
          } else {
            provider.clearMessages();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: provider.successMessage != null
              ? const Color(0xFF0EA5E9)
              : const Color(0xFFF59E0B),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          provider.successMessage != null ? 'Done' : 'Try Again',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B)),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Updating room status...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _markAsDirty(UpdateRoomStatusProvider provider) async {
    final success = await provider.updateRoomStatus(
      roomIds: [widget.roomId],
      roomStatus: widget.currentStatus,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.successMessage ?? 'Room status updated successfully!',
          ),
        ),
      );
      final bookingProvider = Provider.of<StayViewProvider>(
        context,
        listen: false,
      );
      bookingProvider.fetchStayView();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const StayViewScreen()),
        (Route<dynamic> route) => route.isFirst,
      );
    }
  }
}
