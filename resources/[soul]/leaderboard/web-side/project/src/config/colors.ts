export const PRIMARY_COLOR = '#1481a5';

export const PRIMARY_COLOR_TRANSPARENT = '#1481a570';

export const PRIMARY_GRADIENT = `linear-gradient(180deg, ${PRIMARY_COLOR} 0%, ${PRIMARY_COLOR_TRANSPARENT} 83.33%)`;

export const primaryColors = {
  solid: PRIMARY_COLOR,
  '90': `rgba(20, 129, 165, 0.9)`,
  '50': `rgba(20, 129, 165, 0.5)`,
  '40': `rgba(20, 129, 165, 0.4)`,
  '35': `rgba(20, 129, 165, 0.35)`,
  '30': `rgba(20, 129, 165, 0.3)`,
  '20': `rgba(20, 129, 165, 0.2)`,
  '15': `rgba(20, 129, 165, 0.15)`,
};

export const backgroundColors = {
  dark: `rgba(18, 22, 30, 1)`,
  '95': `rgba(18, 22, 30, 0.95)`,
  '90': `rgba(18, 22, 30, 0.9)`,
  '80': `rgba(18, 22, 30, 0.8)`,
  '70': `rgba(18, 22, 30, 0.7)`,
  '60': `rgba(18, 22, 30, 0.6)`,
  '50': `rgba(15, 18, 25, 0.5)`,
  '40': `rgba(15, 18, 25, 0.4)`,
  '30': `rgba(15, 18, 25, 0.3)`,
};

export const statusColors = {
  success: `rgba(34, 197, 94, 0.9)`,
  error: `rgba(239, 68, 68, 0.9)`,
  errorHover: `rgba(239, 68, 68, 0.3)`,
  errorBackground: `rgba(239, 68, 68, 0.2)`,
};

export const borderColors = {
  white: `rgba(255, 255, 255, 0.3)`,
  primary: primaryColors['30'],
  primaryStrong: primaryColors['50'],
};
