import { useCallback, useEffect, useMemo, useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { Comment } from '../types/db';
import { commentsService } from '../services/commentsService';

export function useComments(eventId: string) {
  const queryClient = useQueryClient();
  const [comments, setComments] = useState<Comment[]>([]);
  const [page, setPage] = useState(0);
  const [hasMore, setHasMore] = useState(true);

  const commentsQuery = useQuery({
    queryKey: ['comments', eventId, 0],
    queryFn: () => commentsService.fetchCommentsByEvent(eventId, 0),
    enabled: Boolean(eventId)
  });

  useEffect(() => {
    if (!commentsQuery.data) return;
    setComments(commentsQuery.data);
    setPage(0);
    setHasMore(commentsQuery.data.length > 0);
  }, [commentsQuery.data, eventId]);

  useEffect(() => {
    const unsubscribe = commentsService.subscribeToComments(eventId, inserted => {
      setComments(prev => [inserted, ...prev]);
      queryClient.setQueryData<Comment[]>(['comments', eventId, 0], prev => {
        if (!prev) return [inserted];
        if (prev.some(comment => comment.id === inserted.id)) return prev;
        return [inserted, ...prev];
      });
    });

    return unsubscribe;
  }, [eventId, queryClient]);

  const loadMore = useCallback(async () => {
    if (!hasMore || commentsQuery.isFetching) return;
    const nextPage = page + 1;
    const nextBatch = await commentsService.fetchCommentsByEvent(eventId, nextPage);
    setComments(prev => [...prev, ...nextBatch]);
    setPage(nextPage);
    setHasMore(nextBatch.length > 0);
  }, [commentsQuery.isFetching, eventId, hasMore, page]);

  const createCommentMutation = useMutation({
    mutationFn: ({ body, userId }: { body: string; userId: string }) => commentsService.createComment(eventId, body, userId),
    onSuccess: comment => {
      setComments(prev => [comment, ...prev]);
    }
  });

  const createComment = useCallback(async (body: string, userId: string) => {
    await createCommentMutation.mutateAsync({ body, userId });
  }, [createCommentMutation]);

  return useMemo(
    () => ({ comments, loading: commentsQuery.isLoading || createCommentMutation.isPending, hasMore, loadMore, createComment }),
    [comments, commentsQuery.isLoading, createCommentMutation.isPending, hasMore, loadMore, createComment]
  );
}
