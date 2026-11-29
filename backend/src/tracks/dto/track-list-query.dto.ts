import { Transform } from 'class-transformer';
import { IsArray, IsInt, IsOptional, IsString, Max, Min } from 'class-validator';

const parseInteger = ({ value }: { value: unknown }) =>
  typeof value === 'string' && /^-?\d+$/.test(value) ? Number(value) : value;

const asArray = ({ value }: { value: unknown }) =>
  value === undefined ? [] : Array.isArray(value) ? value : [value];

/**
 * Track controller (TracksController) receives this DTO as query parameters, 
 * and passes to the service layer (TracksService).
 */
export class TrackListQueryDto {
  /** Filter string to search tracks by name, album, or artist. */
  @IsOptional()
  @IsString({ message: 'FILTER_INVALID' })
  filter: string | undefined;

  /** Page number for pagination. */
  @Transform(parseInteger)
  @Max(Number.MAX_SAFE_INTEGER, { message: 'PAGE_INVALID' })
  @Min(0, { message: 'PAGE_INVALID' })
  @IsInt({ message: 'PAGE_INVALID' })
  page = 0;

  /** Page size for pagination. */
  @Transform(parseInteger)
  @Max(1000, { message: 'SIZE_INVALID' })
  @Min(1, { message: 'SIZE_INVALID' })
  @IsInt({ message: 'SIZE_INVALID' })
  size = 20;

  /** Sort criteria for the track list. Each element should be a string representing the field to sort by, 
   * optionally prefixed with '-' for descending order. 
   */
  @Transform(asArray)
  @IsArray({ message: 'SORT_INVALID' })
  @IsString({ each: true, message: 'SORT_INVALID' })
  sort: string[] = [];
}
