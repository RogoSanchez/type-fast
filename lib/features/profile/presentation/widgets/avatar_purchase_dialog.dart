import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/avatar_options.dart';

/// Diálogo de confirmación de compra de [option]. Devuelve `true` si el
/// usuario confirmó, `false` si canceló.
Future<bool> showAvatarPurchaseDialog(
  BuildContext context, {
  required AvatarOption option,
  required int coins,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.avatarBuyConfirmTitle),
      content: Text(context.l10n.avatarBuyConfirmBody(coins, option.price)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
