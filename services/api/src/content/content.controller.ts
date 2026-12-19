import {
  BadRequestException,
  Controller,
  Get,
  Header,
  Headers,
  HttpException,
  HttpStatus,
  Param,
  ParseIntPipe,
  Query,
  Res,
} from '@nestjs/common';
import type { Response } from 'express';
import { ContentService } from './content.service';

/** Cache long : les contenus ne changent qu'avec une nouvelle version publiée. */
const CACHE = 'public, max-age=86400, stale-while-revalidate=604800';

@Controller({ version: '1' })
export class ContentController {
  constructor(private readonly content: ContentService) {}

  /** Pose ETag et cache ; répond 304 si le client a déjà cette version (en-tête If-None-Match). */
  private cacheable(res: Response, key: string, ifNoneMatch?: string): void {
    const etag = this.content.etags.get(key)!;
    res.setHeader('ETag', etag);
    res.setHeader('Cache-Control', CACHE);
    if (ifNoneMatch === etag) throw new HttpException('Not Modified', HttpStatus.NOT_MODIFIED);
  }

  @Get('content/manifest')
  @Header('Cache-Control', 'no-cache')
  manifest() {
    return this.content.manifest();
  }

  @Get('quran/surahs')
  surahs(@Res({ passthrough: true }) res: Response, @Headers('if-none-match') inm?: string) {
    this.cacheable(res, 'quran', inm);
    return { source: this.content.quranSource(), surahs: this.content.surahs() };
  }

  @Get('quran/surahs/:n')
  surah(
    @Param('n', ParseIntPipe) n: number,
    @Res({ passthrough: true }) res: Response,
    @Headers('if-none-match') inm?: string,
  ) {
    const s = this.content.surah(n);
    this.cacheable(res, 'quran', inm);
    return s;
  }

  @Get('quran/surahs/:n/verses/:v')
  verse(@Param('n', ParseIntPipe) n: number, @Param('v', ParseIntPipe) v: number) {
    return this.content.verse(n, v);
  }

  @Get('adhkar/categories')
  categories(
    @Res({ passthrough: true }) res: Response,
    @Query('kind') kind?: string,
    @Headers('if-none-match') inm?: string,
  ) {
    if (kind !== undefined && kind !== 'adhkar' && kind !== 'douaa') {
      throw new BadRequestException('kind doit valoir « adhkar » ou « douaa »');
    }
    this.cacheable(res, 'adhkar', inm);
    return { source: this.content.adhkarSource(), categories: this.content.categories(kind) };
  }

  @Get('adhkar/categories/:id')
  category(@Param('id') id: string) {
    return this.content.category(id);
  }
}
