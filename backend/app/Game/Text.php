<?php

namespace App\Game;

/** Same rules as app/lib/core/text_utils.dart. */
final class Text
{
    private const MAP = [
        'à' => 'a', 'á' => 'a', 'â' => 'a', 'ã' => 'a', 'ä' => 'a', 'å' => 'a', 'ā' => 'a',
        'ç' => 'c', 'ć' => 'c', 'č' => 'c',
        'è' => 'e', 'é' => 'e', 'ê' => 'e', 'ë' => 'e', 'ē' => 'e', 'ę' => 'e',
        'ì' => 'i', 'í' => 'i', 'î' => 'i', 'ï' => 'i', 'ī' => 'i',
        'ñ' => 'n', 'ń' => 'n',
        'ò' => 'o', 'ó' => 'o', 'ô' => 'o', 'õ' => 'o', 'ö' => 'o', 'ø' => 'o', 'ō' => 'o',
        'ù' => 'u', 'ú' => 'u', 'û' => 'u', 'ü' => 'u', 'ū' => 'u',
        'ý' => 'y', 'ÿ' => 'y',
        'š' => 's', 'ś' => 's', 'ß' => 'ss',
        'ž' => 'z', 'ź' => 'z', 'ż' => 'z',
        'œ' => 'oe', 'æ' => 'ae',
    ];

    public static function normalize(string $input): string
    {
        $s = strtr(mb_strtolower(trim($input)), self::MAP);
        $s = preg_replace('/[^a-z0-9]+/', ' ', $s);

        return trim(preg_replace('/\s+/', ' ', $s));
    }

    public static function key(string $input): string
    {
        return str_replace(' ', '', self::normalize($input));
    }

    public static function firstLetter(string $input): ?string
    {
        $key = self::key($input);

        return $key === '' ? null : strtoupper($key[0]);
    }

    public static function startsWith(string $input, string $letter): bool
    {
        return self::firstLetter($input) === strtoupper($letter);
    }

    public static function typoTolerance(int $length): int
    {
        return $length >= 8 ? 2 : ($length >= 4 ? 1 : 0);
    }
}
