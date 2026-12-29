SELECT "id", "id0" AS "remark_id", "remark"
FROM (SELECT "t0"."id", "t0"."sales_order_id", "t0"."state", "order_remark"."id" AS "id0", "order_remark"."remark", "order_remark"."written_on"
        FROM (SELECT "id", "sales_order_id", "state"
                FROM "order_block"
                WHERE "block_type" = 'comment') AS "t0"
            INNER JOIN "order_remark" ON "t0"."sales_order_id" = "order_remark"."sales_order_id") AS "t1"
WHERE "t1"."state" = 'active'
