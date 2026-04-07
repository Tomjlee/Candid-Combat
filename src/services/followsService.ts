import { supabase } from './supabase/client';

export const followsService = {
  async followEvent(eventId: string, userId: string) {
    const { error } = await supabase.from('event_follows').upsert({ event_id: eventId, user_id: userId }, { onConflict: 'user_id,event_id' });
    if (error) throw error;
  },

  async unfollowEvent(eventId: string, userId: string) {
    const { error } = await supabase.from('event_follows').delete().eq('event_id', eventId).eq('user_id', userId);
    if (error) throw error;
  },

  async isFollowing(eventId: string, userId: string) {
    const { data, error } = await supabase
      .from('event_follows')
      .select('event_id')
      .eq('event_id', eventId)
      .eq('user_id', userId)
      .maybeSingle();

    if (error) throw error;
    return Boolean(data);
  },

  async getFollowedEvents(userId: string) {
    const { data, error } = await supabase
      .from('event_follows')
      .select('events(*)')
      .eq('user_id', userId)
      .order('created_at', { ascending: false });

    if (error) throw error;
    return (data ?? []).map((row: any) => row.events).filter(Boolean);
  }
};
