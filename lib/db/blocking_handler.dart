import 'package:ferry/ferry.dart';
import 'package:peer_support_mlmv/db/client.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/block_user.data.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/block_user.req.gql.dart';
import 'package:peer_support_mlmv/db/schemas/__generated__/block_user.var.gql.dart';

const blockUserHandlerKey = "blockUserHandler";

UpdateCacheHandler<GBlockUserData, GBlockUserVars> blockUserHandler =
    (proxy, response) {
  final GBlock? block = response.data?.insert_users_blocks_one;

  if (block == null) return;

  proxy.updateQuery(
    GQueryBlocksReq((b) => b..vars.user_id.value = block.user_id.value),
    (data) => (data ?? GQueryBlocksData()).rebuild(
      (b) => b
        ..users_blocks.add(
          GQueryBlocksData_users_blocks(
            (b) => b
              ..blocked_user_id.value = block.blocked_user_id.value
              ..user_id.value = block.user_id.value,
          ),
        ),
    ),
  );
};

const unblockUserHandlerKey = "unblockUserHandler";

UpdateCacheHandler<GUnblockUserData, GUnblockUserVars> unblockUserHandler =
    (proxy, response) {
  final GBlock? block = response.data?.delete_users_blocks_by_pk;

  if (block == null) return;

  proxy.updateQuery(
    GQueryBlocksReq((b) => b..vars.user_id.value = block.user_id.value),
    (data) => (data ?? GQueryBlocksData()).rebuild(
      (b) => b
        ..users_blocks.removeWhere(
          (p0) =>
              p0.blocked_user_id.value == block.blocked_user_id.value &&
              p0.user_id.value == block.user_id.value,
        ),
    ),
  );
};
