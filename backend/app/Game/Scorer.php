<?php

namespace App\Game;

/** Same rules as app/lib/game/scoring.dart. */
final class Scorer
{
    public const UNIQUE = 10;

    public const SHARED = 0; // a duplicate scores nothing

    /**
     * @param  array<int, array<string, string>>  $answers  userId -> category -> raw
     * @param  array<int, list<string>>  $accepted  userId -> categories accepted by contest
     * @return array<int, array<string, array{status: string, points: int, corrected: ?string}>>
     */
    public static function score(array $answers, string $letter, array $categories, Dictionary $dict, array $accepted = []): array
    {
        $status = [];
        $keys = [];
        $corrected = [];
        foreach ($answers as $uid => $mine) {
            foreach ($categories as $cat) {
                $raw = trim($mine[$cat] ?? '');
                $corrected[$uid][$cat] = null;
                if (Text::key($raw) === '') {
                    $status[$uid][$cat] = 'empty';

                    continue;
                }
                if (! Text::startsWith($raw, $letter)) {
                    $status[$uid][$cat] = 'wrong_letter';

                    continue;
                }
                [$kind, $canonical] = $dict->lookup($cat, $raw);
                if ($kind !== 'unknown') {
                    $status[$uid][$cat] = 'valid';
                    $keys[$uid][$cat] = Text::key($canonical);
                    if ($kind === 'typo') {
                        $corrected[$uid][$cat] = $canonical;
                    }
                } elseif (in_array($cat, $accepted[$uid] ?? [], true)) {
                    $status[$uid][$cat] = 'valid';
                    $keys[$uid][$cat] = Text::key($raw);
                } else {
                    $status[$uid][$cat] = 'unknown';
                }
            }
        }

        $results = [];
        foreach ($answers as $uid => $_) {
            foreach ($categories as $cat) {
                $s = $status[$uid][$cat];
                $points = 0;
                if ($s === 'valid') {
                    $dupes = 0;
                    foreach ($answers as $other => $__) {
                        if ($other !== $uid && ($keys[$other][$cat] ?? null) === $keys[$uid][$cat]) {
                            $dupes++;
                        }
                    }
                    $s = $dupes > 0 ? 'shared' : 'unique';
                    $points = $dupes > 0 ? self::SHARED : self::UNIQUE;
                }
                $results[$uid][$cat] = ['status' => $s, 'points' => $points, 'corrected' => $corrected[$uid][$cat]];
            }
        }

        return $results;
    }
}
