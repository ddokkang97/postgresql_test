package xbolt.cmm.framework.util;

public final class StringUtil {

    private StringUtil() {
    }

    public static String checkNull(Object value, String defaultValue) {
        if (value == null) {
            return defaultValue;
        }
        String text = String.valueOf(value);
        return text.trim().isEmpty() ? defaultValue : text;
    }
}
