SELECT "t"."id", "t"."state", "t"."customer_id", "t"."hold_reason", "t0"."data_day"
FROM (SELECT "order_block"."id", "order_block"."sales_order_id", "order_block"."block_type", "order_block"."state", "order_block"."raised_on", "order_block"."released_at", "sales_order"."code", "sales_order"."customer_id", "sales_order"."delivery_point_id", "sales_order"."channel", "sales_order"."ordered_on", "sales_order"."requested_on", "sales_order"."source", "sales_order"."taken_by_id", "sales_order"."visit_id", "sales_order"."status", "sales_order"."hold_reason", "sales_order"."dc_id"
        FROM "order_block"
            INNER JOIN "sales_order" ON "order_block"."sales_order_id" = "sales_order"."id") AS "t"
    LEFT JOIN (SELECT MAX("day") AS "data_day"
        FROM "stock_day") AS "t0" ON TRUE
WHERE "t"."block_type" = 'payment'
