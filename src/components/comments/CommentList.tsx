import React from 'react';
import { ActivityIndicator, FlatList, StyleSheet, Text, View } from 'react-native';
import type { Comment } from '../../types/db';
import { CommentItem } from './CommentItem';

interface CommentListProps {
  comments: Comment[];
  loading: boolean;
  onLoadMore: () => void;
}

export function CommentList({ comments, loading, onLoadMore }: CommentListProps) {
  return (
    <FlatList
      data={comments}
      keyExtractor={item => item.id}
      renderItem={({ item }) => <CommentItem comment={item} />}
      onEndReached={onLoadMore}
      onEndReachedThreshold={0.35}
      ListEmptyComponent={!loading ? <Text style={styles.empty}>No comments yet.</Text> : null}
      ListFooterComponent={
        loading ? (
          <View style={styles.loaderWrap}>
            <ActivityIndicator color="#38bdf8" />
          </View>
        ) : null
      }
      contentContainerStyle={styles.content}
    />
  );
}

const styles = StyleSheet.create({
  content: { paddingBottom: 20 },
  empty: { color: '#94a3b8', textAlign: 'center', marginTop: 16 },
  loaderWrap: { paddingVertical: 12 }
});
