import { supabase } from './supabase/client';
import type { Event, LiveUpdate, Bout } from '../types/db';

export const eventsService = {
  async fetchLiveEvents() {
    const { data, error } = await supabase
      .from('events')
      .select('*, promotion:promotions(*)')
      .eq('status', 'live')
      .order('start_time', { ascending: true })
      .limit(10);
    if (error) throw error;
    return (data ?? []) as Event[];
  },

  async fetchUpcomingEvents() {
    const nowIso = new Date().toISOString();
    const { data, error } = await supabase
      .from('events')
      .select('*, promotion:promotions(*)')
      .gte('start_time', nowIso)
      .in('status', ['scheduled', 'live'])
      .order('start_time', { ascending: true })
      .limit(20);
    if (error) throw error;
    return (data ?? []) as Event[];
  },

  async fetchRecentResults() {
    const { data, error } = await supabase
      .from('events')
      .select('*, promotion:promotions(*)')
      .eq('status', 'completed')
      .order('start_time', { ascending: false })
      .limit(20);
    if (error) throw error;
    return (data ?? []) as Event[];
  },

  async getHomeSections() {
    const [liveEvents, upcomingEvents, recentResults] = await Promise.all([
      this.fetchLiveEvents(),
      this.fetchUpcomingEvents(),
      this.fetchRecentResults()
    ]);

    return { liveEvents, upcomingEvents, recentResults };
  },

  async fetchEventById(eventId: string) {
    const { data, error } = await supabase.from('events').select('*, promotion:promotions(*)').eq('id', eventId).single();
    if (error) throw error;
    return data as Event;
  },

  async fetchEventBouts(eventId: string) {
    const { data, error } = await supabase
      .from('bouts')
      .select('*, fighter_red:fighters!bouts_fighter_red_id_fkey(*), fighter_blue:fighters!bouts_fighter_blue_id_fkey(*)')
      .eq('event_id', eventId)
      .order('bout_order', { ascending: true });

    if (error) throw error;
    return (data ?? []) as Bout[];
  },

  async subscribeToEventUpdates(eventId: string, onInsert: (update: LiveUpdate) => void) {
    const channel = supabase
      .channel(`event-updates:${eventId}`)
      .on(
        'postgres_changes',
        { event: 'INSERT', schema: 'public', table: 'live_updates', filter: `event_id=eq.${eventId}` },
        payload => onInsert(payload.new as LiveUpdate)
      )
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  },

  async fetchEventUpdates(eventId: string) {
    const { data, error } = await supabase
      .from('live_updates')
      .select('*')
      .eq('event_id', eventId)
      .order('provider_timestamp', { ascending: false, nullsFirst: false })
      .order('created_at', { ascending: false })
      .limit(100);

    if (error) throw error;
    return (data ?? []) as LiveUpdate[];
  },

  async getEventById(eventId: string) {
    return this.fetchEventById(eventId);
  },

  async getEventBouts(eventId: string) {
    return this.fetchEventBouts(eventId);
  },

  async getLiveUpdates(eventId: string) {
    return this.fetchEventUpdates(eventId);
  }
};
