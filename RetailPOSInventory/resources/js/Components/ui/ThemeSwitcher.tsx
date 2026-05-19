import { useFlyonTheme } from '@/hooks/useFlyonTheme';
import { lucideIconClass, lucideIconProps } from '@/lib/icons';
import { themeIcon } from '@/lib/themes';

export default function ThemeSwitcher() {
    const { theme, setTheme } = useFlyonTheme();
    const Icon = themeIcon(theme);
    const nextTheme = theme === 'light' ? 'black' : 'light';

    return (
        <button
            type="button"
            className="enterprise-header-btn"
            onClick={() => setTheme(nextTheme)}
            aria-label={`Switch to ${nextTheme} theme`}
            title={
                theme === 'light'
                    ? 'Switch to black theme'
                    : 'Switch to light theme'
            }
        >
            <Icon className={lucideIconClass} {...lucideIconProps} />
        </button>
    );
}
