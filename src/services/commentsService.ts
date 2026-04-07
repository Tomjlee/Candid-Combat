import { supabase } from './supabase/client';
import type { Comment } from '../types/db';

const PAGE_SIZE = 20;

export const commentsService = {
  async fetchCommentsByEvent(eventId: string, page = 0) {
    const from = page * PAGE_SIZE;
    const to = from + PAGE_SIZE - 1;

    const { data, error } = await supabase
      .from('comments')
      .select('id,event_id,user_id,parent_comment_id,body,status,like_count,created_at,updated_at,profiles!comments_user_id_fkey(id,username,avatar_url)')
      .eq('event_id', eventId)
      .eq('status', 'active')
      .order('created_at', { ascending: false })
      .range(from, to);

    if (error) throw error;

    return (data ?? []).map((item: any) => ({
      id: item.id,
      event_id: item.event_id,
      user_id: item.user_id,
      parent_comment_id: item.parent_comment_id,
      body: item.body,
      status: item.status,
      like_count: item.like_count,
      created_at: item.created_at,
      updated_at: item.updated_at,
      profile: item.profiles
    })) as Comment[];
  },

  async createComment(eventId: string, body: string, userId: string, parentCommentId: string | null = null) {
    const { data, error } = await supabase
      .from('comments')
      .insert({ event_id: eventId, body, user_id: userId, parent_comment_id: parentCommentId })
      .select('id,event_id,user_id,parent_comment_id,body,status,like_count,created_at,updated_at')
      .single();

    if (error) throw error;
    return data as Comment;
  },

  subscribeToComments(eventId: string, onInsert: (comment: Comment) => void) {
    const channel = supabase
      .channel(`comments:${eventId}`)
      .on(
        'postgres_changes',
        { event: 'INSERT', schema: 'public', table: 'comments', filter: `event_id=eq.${eventId}` },
        payload => {
          const newComment = payload.new as Comment;
          if (newComment.status === 'active') onInsert(newComment);
        }
      )
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  },

  async getComments(eventId: string, page = 0) {
    return this.fetchCommentsByEvent(eventId, page);
  },

  subscribeToEventComments(eventId: string, onInsert: (comment: Comment) => void) {
    return this.subscribeToComments(eventId, onInsert);
  }
};

export { PAGE_SIZE };
