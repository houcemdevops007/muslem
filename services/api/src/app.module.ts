import { Module } from '@nestjs/common';
import { ContentController } from './content/content.controller';
import { CONTENT_DIR, ContentService } from './content/content.service';
import { HealthController } from './health/health.controller';

@Module({
  controllers: [ContentController, HealthController],
  providers: [{ provide: ContentService, useFactory: () => new ContentService(CONTENT_DIR) }],
})
export class AppModule {}
