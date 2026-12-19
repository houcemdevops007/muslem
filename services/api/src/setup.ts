import { INestApplication, VersioningType } from '@nestjs/common';
import compression from 'compression';
import helmet from 'helmet';

/** Configuration commune à l'application et aux tests. */
export function configureApp(app: INestApplication): INestApplication {
  app.use(helmet());
  app.use(compression());
  app.setGlobalPrefix('api', { exclude: ['health'] });
  app.enableVersioning({ type: VersioningType.URI, defaultVersion: '1' });
  // Aucun cookie, aucun traceur : l'API ne sert que des contenus publics.
  app.enableCors({ origin: true, methods: ['GET', 'HEAD'], credentials: false });
  app.enableShutdownHooks();
  return app;
}
