# BlastRadius Example - Mermaid Format

This is an example of cascade deletion visualization in Mermaid format.

```mermaid
graph TD
    User -->|profile|destroy| node1[Profile]
    User -->|sessions|delete_all| node2[Session]
    User -->|login_histories|delete_all| node3[LoginHistory]
    User -->|blogs|destroy| node4[Blog]
    node4 -->|articles|destroy| node5[Article]
    node5 -->|article_comments|destroy| node6[ArticleComment]
    node6 -->|article_reactions|destroy| node7[ArticleReaction]
    node5 -->|article_tags|delete_all| node8[ArticleTag]
    User -->|stores|destroy| node9[Store]
    node9 -->|products|destroy| node10[Product]
    node10 -->|product_images|delete_all| node11[ProductImage]
    node10 -->|product_reviews|destroy| node12[ProductReview]
    node12 -->|review_replies|destroy| node13[ReviewReply]
    node9 -->|orders|destroy| node14[Order]
    node14 -->|order_items|destroy| node15[OrderItem]
    node14 -->|payments|destroy| node16[Payment]
    node16 -->|payment_refunds|destroy| node17[PaymentRefund]
    node14 -->|shipments|destroy| node18[Shipment]
    node18 -->|shipment_events|delete_all| node19[ShipmentEvent]
    User -->|orders|destroy| node20[Order]
    node20 -->|order_items|destroy| node21[OrderItem]
    node20 -->|payments|destroy| node22[Payment]
    node22 -->|payment_refunds|destroy| node23[PaymentRefund]
    node20 -->|shipments|destroy| node24[Shipment]
    node24 -->|shipment_events|delete_all| node25[ShipmentEvent]
    User -->|albums|destroy| node26[Album]
    node26 -->|photos|destroy| node27[Photo]
    node27 -->|photo_comments|destroy| node28[PhotoComment]
    node27 -->|photo_likes|delete_all| node29[PhotoLike]
    User -->|videos|destroy| node30[Video]
    node30 -->|video_comments|destroy| node31[VideoComment]
    User -->|notifications|destroy_async| node32[Notification]
    User -->|email_subscriptions|destroy| node33[EmailSubscription]
    node33 -->|email_logs|delete_all| node34[EmailLog]
```

## How to Use

Copy the Mermaid code block above and paste it into:
- GitHub README.md or issues
- GitLab documentation
- Mermaid Live Editor: https://mermaid.live/

The diagram will render automatically showing the cascade deletion relationships.
