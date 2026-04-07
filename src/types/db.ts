export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

export type AppRole = 'user' | 'moderator' | 'admin';
export type EventStatus = 'scheduled' | 'live' | 'completed' | 'canceled';
export type CommentStatus = 'active' | 'hidden' | 'deleted';
export type ReportStatus = 'open' | 'reviewed' | 'dismissed' | 'actioned';

export interface Profile {
  id: string;
  username: string | null;
  avatar_url: string | null;
  is_banned: boolean;
  role: AppRole;
  created_at: string;
}

export interface Promotion {
  id: string;
  external_id: string | null;
  name: string;
  sport_type: string;
  created_at: string;
}

export interface Event {
  id: string;
  external_id: string | null;
  promotion_id: string | null;
  name: string;
  sport_type: string;
  venue_name: string | null;
  city: string | null;
  country: string | null;
  start_time: string;
  status: EventStatus;
  main_image_url: string | null;
  created_at: string;
  updated_at: string;
  promotion?: Promotion | null;
}

export interface Fighter {
  id: string;
  external_id: string | null;
  full_name: string;
  nickname: string | null;
  country: string | null;
  created_at: string;
}

export interface Bout {
  id: string;
  external_id: string | null;
  event_id: string;
  fighter_red_id: string | null;
  fighter_blue_id: string | null;
  weight_class: string | null;
  bout_order: number;
  is_main_event: boolean;
  status: string;
  result_text: string | null;
  winner_fighter_id: string | null;
  scheduled_rounds: number | null;
  current_round: number | null;
  round_time_display: string | null;
  created_at: string;
  updated_at: string;
  fighter_red?: Fighter | null;
  fighter_blue?: Fighter | null;
}

export interface LiveUpdate {
  id: string;
  event_id: string;
  bout_id: string | null;
  source_type: string;
  update_type: string;
  body: string;
  provider_timestamp: string | null;
  created_at: string;
}

export interface Comment {
  id: string;
  event_id: string;
  user_id: string;
  parent_comment_id: string | null;
  body: string;
  status: CommentStatus;
  like_count: number;
  created_at: string;
  updated_at: string;
  profile?: Pick<Profile, 'id' | 'username' | 'avatar_url'>;
}

export interface EventFollow {
  id: string;
  event_id: string;
  user_id: string;
  created_at: string;
}

export interface CommentReport {
  id: string;
  comment_id: string;
  reporter_user_id: string;
  reason_code: string;
  details: string | null;
  status: ReportStatus;
  created_at: string;
}

export interface NotificationToken {
  id: string;
  user_id: string;
  expo_push_token: string;
  platform: string | null;
  created_at: string;
  updated_at: string;
}
