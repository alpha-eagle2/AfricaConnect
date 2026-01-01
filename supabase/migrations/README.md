# Database Migrations

This directory contains SQL migration files for the database schema.

## Migration Files

1. **20240101000000_initial_schema.sql**
   - Creates all database tables
   - Sets up enums, indexes, and triggers
   - Creates helper functions

2. **20240101000001_rls_policies.sql**
   - Enables Row Level Security on all tables
   - Creates RLS policies for each table
   - Sets up security helper functions

## Running Migrations

### Option 1: Supabase Dashboard

1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Copy and paste the contents of each migration file
4. Run them in order (schema first, then RLS policies)

### Option 2: Supabase CLI

```bash
# Install Supabase CLI (if not installed)
npm install -g supabase

# Link to your project
supabase link --project-ref your-project-ref

# Run migrations
supabase db push
```

### Option 3: Direct SQL Execution

You can also run the migrations directly via psql or any PostgreSQL client connected to your Supabase database.

## Migration Order

**IMPORTANT**: Run migrations in this exact order:

1. `20240101000000_initial_schema.sql` - Must run first
2. `20240101000001_rls_policies.sql` - Must run after schema

## Verification

After running migrations, verify:

1. All tables exist: `profiles`, `startups`, `startup_metrics`, `investors`, `messages`, `verifications`
2. RLS is enabled on all tables
3. Policies are created (check in Supabase dashboard under Authentication > Policies)
4. Triggers are active (check in Supabase dashboard under Database > Triggers)

## Troubleshooting

If you encounter errors:

1. **Foreign key errors**: Ensure `auth.users` table exists (created by Supabase Auth)
2. **Permission errors**: Ensure you're using the service role key or have proper database permissions
3. **RLS policy errors**: Check that the schema migration ran successfully first

## Rollback

To rollback migrations, you'll need to manually drop tables and policies. This is a destructive operation:

```sql
-- WARNING: This will delete all data!
DROP TABLE IF EXISTS verifications CASCADE;
DROP TABLE IF EXISTS messages CASCADE;
DROP TABLE IF EXISTS investors CASCADE;
DROP TABLE IF EXISTS startup_metrics CASCADE;
DROP TABLE IF EXISTS startups CASCADE;
DROP TABLE IF EXISTS profiles CASCADE;
DROP TYPE IF EXISTS message_status CASCADE;
DROP TYPE IF EXISTS verification_status CASCADE;
DROP TYPE IF EXISTS startup_stage CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;
```

