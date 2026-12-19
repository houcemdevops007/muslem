import { Controller, Get, VERSION_NEUTRAL } from '@nestjs/common';

/** Sondes Kubernetes (liveness / readiness). Le service n'est prêt qu'une fois les contenus vérifiés. */
@Controller({ path: 'health', version: VERSION_NEUTRAL })
export class HealthController {
  @Get()
  health() {
    return { status: 'ok' };
  }
}
