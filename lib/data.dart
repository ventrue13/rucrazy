import 'package:supabase_flutter/supabase_flutter.dart';

/// 全局 Supabase 客户端 getter
SupabaseClient get supabase => Supabase.instance.client;

/// 测试图片, 占位符
final String testImageUrl =
    "https://mexfhfszeqhfcjzdwfgh.supabase.co/storage/v1/object/public/test/idle.png";
