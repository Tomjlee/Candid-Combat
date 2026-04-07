import { supabase } from './supabase/client';

export const moderationService = {
  async reportComment(commentId: string, reporterUserId: string, reasonCode: string, details?: string) {
    const { error } = await supabase.from('comment_reports').insert({
      comment_id: commentId,
      reporter_user_id: reporterUserId,
      reason_code: reasonCode,
      details: details ?? null
    });

    if (error) throw error;
  },

  async hideComment(commentId: string) {
    const { error } = await supabase.from('comments').update({ status: 'hidden' }).eq('id', commentId);
    if (error) throw error;
  },

  async banUser(userId: string) {
    const { error } = await supabase.from('profiles').update({ is_banned: true }).eq('id', userId);
    if (error) throw error;
  }
};
