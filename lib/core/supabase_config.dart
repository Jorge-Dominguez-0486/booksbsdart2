import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://bkibckexagghsnnksunl.supabase.co';
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJraWJja2V4YWdnaHNubmtzdW5sIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcwMzg1NzYsImV4cCI6MjA5MjYxNDU3Nn0.1ZhUWAcQZZOUGG1jxAoaZh5Ha4JVq1gXK7HpC-qtCOg';

final supabase = Supabase.instance.client;