import '../services/auth.dart';
import 'package:intl/intl.dart' show DateFormat;

Future<void> updateCrazyStats(int value, String text) async {
  final oldStat = await supabase
      .from('profiles')
      .select('recent_crazy_stats')
      .eq('id', supabase.auth.currentUser!.id)
      .single();

  await supabase
      .from('profiles')
      .update({
        'today_fortune': {'score': value, 'text': text},
        'recent_crazy_stats': {
          ...?oldStat['recent_crazy_stats'],
          DateFormat('yyyy-MM-dd').format(DateTime.now()): value,
        },
      })
      .eq('id', supabase.auth.currentUser!.id);
}
