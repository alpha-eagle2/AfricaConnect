# Database Schema Documentation

## Overview

This document describes the database schema for the Africa-Focused Startup–Investor Matchmaking Platform. The schema is designed to support three user roles: Founders, Investors, and Admins.

## Schema Design Decisions

### 1. User Management

**Decision**: Extend Supabase `auth.users` with a `profiles` table rather than storing all user data in auth.

**Rationale**:
- Supabase auth handles authentication securely
- Profiles table allows flexible role-based data storage
- Separation of concerns: auth vs. application data
- Easy to extend with additional profile fields

**Implementation**:
- `profiles` table references `auth.users(id)`
- Automatic profile creation via trigger on user signup
- Role stored in profiles table (founder, investor, admin)

### 2. Role System

**Decision**: Single role per user stored in `profiles.role` enum.

**Rationale**:
- Simple and clear: one user = one role
- Prevents role confusion
- Easy to query and enforce permissions
- Enum ensures data integrity

**Roles**:
- `founder`: Creates and manages startup profiles
- `investor`: Browses startups and messages founders
- `admin`: Verifies users and moderates platform

### 3. Startup Data Structure

**Decision**: Separate `startups` and `startup_metrics` tables.

**Rationale**:
- Startups table: public-facing profile data
- Metrics table: financial/growth data (can be private)
- Allows different access controls
- Metrics can be updated independently
- One-to-one relationship (enforced by UNIQUE constraint)

**Key Fields**:
- `is_public`: Controls visibility to investors
- `is_verified`: Admin-verified startups
- `is_featured`: Highlighted startups
- `view_count`: Analytics tracking

### 4. Investor Profiles

**Decision**: Separate `investors` table linked to profiles.

**Rationale**:
- Investors have different data needs than founders
- Investment preferences and portfolio info
- Can be extended with additional investor-specific fields
- Clean separation of concerns

### 5. Messaging System

**Decision**: One-to-one messaging with strict rules.

**Rules**:
- Only investors can initiate conversations
- Founders can only reply
- Messages linked to startups (optional)
- Status tracking (sent, delivered, read)

**Rationale**:
- Prevents spam from founders
- Ensures quality conversations
- Startup context helps investors understand context
- Read receipts improve UX

### 6. Verification System

**Decision**: Centralized `verifications` table for all entity types.

**Rationale**:
- Single table for user and startup verifications
- `entity_type` field distinguishes verification target
- Admin workflow: pending → approved/rejected
- Audit trail with admin notes and timestamps

## Table Relationships

```
auth.users
    ↓ (1:1)
profiles
    ↓ (1:1 if investor)
investors
    ↓ (1:many if founder)
startups
    ↓ (1:1)
startup_metrics
    ↓ (many:many via messages)
messages
    ↓ (many:1)
verifications
```

## Row Level Security (RLS) Policies

### General Principles

1. **Public Read Access**: Most profile and startup data is publicly readable
2. **Own Data Management**: Users can only modify their own data
3. **Role-Based Access**: Different permissions for founders, investors, admins
4. **Admin Override**: Admins can view and modify all data

### Profile Policies

- ✅ Everyone can read profiles
- ✅ Users can update their own profile
- ✅ Admins can update any profile

### Startup Policies

- ✅ Everyone can read public startups
- ✅ Founders can read their own startups (even if private)
- ✅ Investors can read public startups
- ✅ Founders can CRUD their own startups
- ✅ Admins can CRUD any startup

### Startup Metrics Policies

- ✅ Founders can view/manage metrics for their startups
- ✅ Investors can view metrics for public startups only
- ✅ Admins can view/manage all metrics

### Investor Policies

- ✅ Everyone can read investor profiles
- ✅ Investors can update their own profile
- ✅ Admins can update any investor profile

### Message Policies

- ✅ Users can view messages they sent or received
- ✅ Investors can send messages to founders
- ✅ Founders can reply to messages from investors
- ✅ Admins can view all messages

### Verification Policies

- ✅ Users can view/create their own verification requests
- ✅ Admins can view/update all verifications

## Indexes

Indexes are created on:
- Foreign keys (for join performance)
- Frequently filtered columns (role, country, industry, stage)
- Search columns (is_public, is_verified, is_featured)
- Message ordering (created_at DESC)

## Triggers

1. **Auto-create profile**: Creates profile when user signs up
2. **Updated_at timestamps**: Automatically updates `updated_at` on all tables

## Helper Functions

- `is_admin()`: Check if current user is admin
- `is_founder()`: Check if current user is founder
- `is_investor()`: Check if current user is investor

## Data Types

### Enums

- `user_role`: founder, investor, admin
- `startup_stage`: idea, mvp, early_stage, growth, scale, mature
- `verification_status`: pending, approved, rejected
- `message_status`: sent, delivered, read

### Financial Fields

- All monetary amounts use `DECIMAL(12, 2)` for precision
- Currency stored as TEXT (ISO codes: USD, EUR, ZAR, NGN, etc.)
- Funding ranges validated with CHECK constraint

## Security Considerations

1. **RLS Enabled**: All tables have RLS enabled
2. **No Public Writes**: Only authenticated users can write
3. **Role Validation**: Policies check user roles
4. **Cascade Deletes**: Proper foreign key cascades
5. **Admin Functions**: Helper functions use SECURITY DEFINER for admin checks

## Migration Strategy

Migrations are numbered with timestamps:
- `20240101000000_initial_schema.sql`: Creates all tables, indexes, triggers
- `20240101000001_rls_policies.sql`: Enables RLS and creates all policies

Run migrations in order via Supabase dashboard or CLI.

## Future Considerations

Potential extensions:
- Startup tags/categories (many-to-many)
- Investment history tracking
- Notification preferences
- Saved searches for investors
- Analytics events table
- File uploads metadata table

