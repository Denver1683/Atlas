import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:url_launcher/url_launcher.dart';

// 🚀 Added single safe import
import '../l10n/app_localizations.dart';

class ReusableMerchantCard extends StatelessWidget {
  final String name;
  final String address;
  final double distance;
  final String? status;
  final String? activeAlbum;
  final String? contactName;
  final String? phoneNumber;
  final String? notes;

  final VoidCallback onAddToRoute;
  final VoidCallback onApproached;
  final VoidCallback onAccepted;
  final VoidCallback onRejected;
  final VoidCallback onIrrelevant;
  final VoidCallback onUnarchive;

  final Function(String newContact, String newPhone, String newNotes)
  onEditDetails;

  final bool allowAcceptedRemoval;

  const ReusableMerchantCard({
    super.key,
    required this.name,
    required this.address,
    required this.distance,
    this.status,
    this.activeAlbum,
    this.contactName,
    this.phoneNumber,
    this.notes,
    required this.onAddToRoute,
    required this.onApproached,
    required this.onAccepted,
    required this.onRejected,
    required this.onIrrelevant,
    required this.onUnarchive,
    required this.onEditDetails,
    this.allowAcceptedRemoval = false,
  });

  Future<void> _makePhoneCall(String rawPhone) async {
    final String cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');

    if (cleanPhone.isEmpty) return;

    final Uri url = Uri.parse('tel:$cleanPhone');

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _launchWhatsApp(String rawPhone) async {
    String cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d]'), '');

    if (cleanPhone.isEmpty) return;

    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }

    final Uri url = Uri.parse('https://wa.me/$cleanPhone');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showEditDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final TextEditingController contactCtrl = TextEditingController(
      text: contactName ?? "",
    );

    final TextEditingController phoneCtrl = TextEditingController(
      text: phoneNumber ?? "",
    );

    final TextEditingController notesCtrl = TextEditingController(
      text: notes ?? "",
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          l10n.editDataTitle(name),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF003366),
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: contactCtrl,
                decoration: InputDecoration(
                  labelText: l10n.contactPersonNameLabel,
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumberLabel,
                  prefixIcon: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.acquisitionNotesLabel,
                  prefixIcon: const Icon(Icons.note_alt),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel), // Reusing existing translation
          ),
          ElevatedButton(
            onPressed: () {
              onEditDetails(
                contactCtrl.text.trim(),
                phoneCtrl.text.trim(),
                notesCtrl.text.trim(),
              );

              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003366),
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.saveUpdatesBtn),
          ),
        ],
      ),
    );
  }

  bool get _isSuggested => status == 'suggested';
  bool get _isIrrelevant => status == 'irrelevant';
  bool get _isApproached => status == 'approached';
  bool get _isRejected => status == 'rejected';
  bool get _isAccepted => status == 'accepted';

  bool get _isArchiveHistoryStatus {
    return _isIrrelevant || _isApproached || _isRejected;
  }

  Color _statusColor() {
    if (_isAccepted) return Colors.green;
    if (_isRejected) return Colors.red;
    if (_isApproached) return const Color(0xFFF2AE1C);
    if (_isIrrelevant) return Colors.blueGrey;
    if (_isSuggested) return Colors.purple;

    return const Color(0xFF003366);
  }

  IconData _statusIcon() {
    if (_isAccepted) return Icons.check_circle;
    if (_isRejected) return Icons.cancel;
    if (_isApproached) return Icons.directions_walk;
    if (_isIrrelevant) return Icons.delete_sweep_outlined;
    if (_isSuggested) return Icons.auto_awesome;

    return Icons.storefront;
  }

  String? _statusLabel(AppLocalizations l10n) {
    if (_isAccepted) return l10n.statusAccepted;
    if (_isRejected) return l10n.statusRejected;
    if (_isApproached) return l10n.statusApproached;
    if (_isIrrelevant) return l10n.statusIrrelevant;
    if (_isSuggested) return l10n.statusSuggested;

    return null;
  }

  ActionPane? _buildStartActionPane(AppLocalizations l10n) {
    if (_isSuggested || _isAccepted || _isArchiveHistoryStatus) {
      return null;
    }

    return ActionPane(
      motion: const ScrollMotion(),
      extentRatio: 0.25,
      children: [
        SlidableAction(
          onPressed: (_) => onIrrelevant(),
          backgroundColor: Colors.blueGrey.shade600,
          foregroundColor: Colors.white,
          icon: Icons.auto_delete_outlined,
          label: l10n.actionIrrelevant,
        ),
      ],
    );
  }

  ActionPane? _buildEndActionPane(bool isAddedToRoute, AppLocalizations l10n) {
    if (_isSuggested) {
      return null;
    }

    if (_isAccepted) {
      if (!allowAcceptedRemoval) {
        return null;
      }

      return ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.35,
        children: [
          SlidableAction(
            onPressed: (_) => onUnarchive(),
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            icon: Icons.remove_circle_outline,
            label: l10n.actionRemove,
          ),
        ],
      );
    }

    if (_isArchiveHistoryStatus) {
      return ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.35,
        children: [
          SlidableAction(
            onPressed: (_) => onUnarchive(),
            backgroundColor: Colors.teal.shade600,
            foregroundColor: Colors.white,
            icon: Icons.unarchive_outlined,
            label: l10n.actionUnarchive,
          ),
        ],
      );
    }

    return ActionPane(
      motion: const ScrollMotion(),
      extentRatio: 0.85,
      children: [
        SlidableAction(
          onPressed: (_) => onAddToRoute(),
          backgroundColor: isAddedToRoute
              ? Colors.redAccent
              : Colors.blueAccent,
          foregroundColor: Colors.white,
          icon: isAddedToRoute ? Icons.playlist_remove : Icons.playlist_add,
          label: isAddedToRoute ? l10n.actionRemove : l10n.actionRoute,
        ),
        SlidableAction(
          onPressed: (_) => onApproached(),
          backgroundColor: const Color(0xFFF2AE1C),
          foregroundColor: Colors.white,
          icon: Icons.directions_walk,
          label: l10n.actionApproach,
        ),
        SlidableAction(
          onPressed: (_) => onAccepted(),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          icon: Icons.check_circle,
          label: l10n.actionAccept,
        ),
        SlidableAction(
          onPressed: (_) => onRejected(),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          icon: Icons.cancel,
          label: l10n.actionReject,
        ),
      ],
    );
  }

  Widget _buildStatusChip(AppLocalizations l10n) {
    final label = _statusLabel(l10n);

    if (label == null) return const SizedBox.shrink();

    final color = _statusColor();

    return Padding(
      padding: const EdgeInsets.only(top: 4.0, right: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildAlbumChip(AppLocalizations l10n) {
    final bool isAddedToRoute = activeAlbum != null && activeAlbum!.isNotEmpty;

    if (!isAddedToRoute) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.purple.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          l10n.albumPrefix(activeAlbum!),
          style: const TextStyle(
            fontSize: 10,
            color: Colors.purple,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCompleteAddressBlock(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF003366).withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF003366).withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: Color(0xFF003366),
              ),
              const SizedBox(width: 4),
              Text(
                l10n.completeAddress,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF003366),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            address.isNotEmpty ? address : l10n.noAddressAvailable,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade800,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    final bool isAddedToRoute = activeAlbum != null && activeAlbum!.isNotEmpty;
    final Color statusColor = _statusColor();

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 2, 12, 6),
      elevation: 1.5,
      clipBehavior: Clip.antiAlias,
      child: Slidable(
        key: ValueKey('$name-$status-$activeAlbum'),
        startActionPane: _buildStartActionPane(l10n),
        endActionPane: _buildEndActionPane(isAddedToRoute, l10n),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: statusColor.withValues(alpha: 0.1),
              child: Icon(_statusIcon(), color: statusColor),
            ),
            title: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(address, maxLines: 1, overflow: TextOverflow.ellipsis),
                Wrap(children: [_buildStatusChip(l10n), _buildAlbumChip(l10n)]),
              ],
            ),
            trailing: _isSuggested
                ? ElevatedButton.icon(
                    onPressed: onAddToRoute,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 12),
                    label: Text(
                      l10n.addBtn,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : Text(
                    l10n.distanceKm(distance.toStringAsFixed(2)),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: myBlue,
                    ),
                  ),
            children: [
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: Color(0xFFEEEEEE),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCompleteAddressBlock(l10n),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.contactPrefix(
                                  contactName?.isNotEmpty == true
                                      ? contactName!
                                      : l10n.notSetYet,
                                ),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.phonePrefix(
                                  phoneNumber?.isNotEmpty == true
                                      ? phoneNumber!
                                      : l10n.phoneEmpty,
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (phoneNumber?.isNotEmpty == true) ...[
                          IconButton(
                            icon: const Icon(
                              Icons.phone_in_talk,
                              color: Colors.blueAccent,
                              size: 20,
                            ),
                            onPressed: () => _makePhoneCall(phoneNumber!),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.chat,
                              color: Colors.green,
                              size: 20,
                            ),
                            onPressed: () => _launchWhatsApp(phoneNumber!),
                          ),
                        ],
                        IconButton(
                          icon: const Icon(
                            Icons.edit_note,
                            color: myBlue,
                            size: 22,
                          ),
                          onPressed: () => _showEditDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.edit_calendar,
                                size: 12,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.internalNotes,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            notes?.isNotEmpty == true
                                ? notes!
                                : l10n.noLoggedNotes,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontStyle: notes?.isNotEmpty == true
                                  ? FontStyle.normal
                                  : FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
