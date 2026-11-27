<?php

namespace App\Game;

use App\Models\LearnedWord;

/**
 * Word lists of one language: resources/dict/<lang>.json plus common.json,
 * plus words accepted by players through contest votes.
 */
final class Dictionary
{
    public const LANGUAGES = ['fr', 'en', 'es', 'pt'];

    public const ORDER = [
        'first_name', 'last_name', 'country', 'city', 'animal', 'job', 'food', 'fruit',
        'object', 'brand', 'celebrity', 'sport', 'football_club', 'footballer', 'film',
        'series', 'fictional_character', 'music', 'body_part', 'expression',
    ];

    private const PERSON = ['celebrity', 'footballer', 'music', 'fictional_character'];

    /** @var array<string, string> */
    private array $names = [];

    /** @var array<string, array<string, array<string, string>>> category -> letter -> key -> display */
    private array $index = [];

    /** @var array<string, self> */
    private static array $cache = [];

    public static function for(string $language): self
    {
        $language = in_array($language, self::LANGUAGES, true) ? $language : 'en';

        return self::$cache[$language] ??= new self($language);
    }

    public static function flush(): void
    {
        self::$cache = [];
    }

    private function __construct(public readonly string $language)
    {
        $dir = resource_path('dict');
        $lang = json_decode(file_get_contents("$dir/$language.json"), true);
        foreach ($lang['categories'] as $id => $cat) {
            $this->names[$id] = $cat['name'];
            $this->addWords($id, $cat['words'] ?? []);
        }
        $common = json_decode(file_get_contents("$dir/common.json"), true);
        foreach ($common['categories'] as $id => $cat) {
            $this->names[$id] ??= $cat['names'][$language] ?? $cat['names']['en'];
            $this->addWords($id, $cat['words']);
        }
        foreach (LearnedWord::where('language', $language)->get() as $w) {
            $this->add($w->category_id, $w->word, $w->word_key);
        }
    }

    private function addWords(string $id, array $words): void
    {
        foreach ($words as $w) {
            $this->add($id, $w, Text::key($w));
            if (in_array($id, self::PERSON, true)) {
                $parts = explode(' ', $w);
                $last = Text::key(end($parts));
                if (count($parts) > 1 && strlen($last) >= 4) {
                    $this->add($id, end($parts), $last);
                }
            }
        }
    }

    public function add(string $category, string $display, string $key): void
    {
        if ($key === '') {
            return;
        }
        $letter = strtoupper($key[0]);
        $this->index[$category][$letter][$key] ??= $display;
    }

    public function isBuiltIn(string $category): bool
    {
        return isset($this->names[$category]);
    }

    public function name(string $category): string
    {
        return $this->names[$category] ?? (str_starts_with($category, 'custom:') ? substr($category, 7) : $category);
    }

    /** @return list<array{id: string, name: string}> */
    public function categories(): array
    {
        return array_values(array_map(
            fn ($id) => ['id' => $id, 'name' => $this->names[$id]],
            array_filter(self::ORDER, fn ($id) => isset($this->names[$id])),
        ));
    }

    /**
     * @return array{0: string, 1: ?string} [kind exact|typo|unknown, canonical]
     */
    public function lookup(string $category, string $answer): array
    {
        $key = Text::key($answer);
        if ($key === '') {
            return ['unknown', null];
        }
        $entries = $this->index[$category][strtoupper($key[0])] ?? [];
        if (isset($entries[$key])) {
            return ['exact', $entries[$key]];
        }
        if (strlen($key) > 3) {
            foreach (['s', 'x', 'e', 'es'] as $suffix) {
                if (str_ends_with($key, $suffix)) {
                    $base = substr($key, 0, -strlen($suffix));
                    if (isset($entries[$base])) {
                        return ['exact', $entries[$base]];
                    }
                }
            }
        }
        $tolerance = Text::typoTolerance(strlen($key));
        if ($tolerance === 0) {
            return ['unknown', null];
        }
        $best = null;
        $bestDistance = $tolerance + 1;
        foreach ($entries as $k => $display) {
            if (abs(strlen($k) - strlen($key)) > $tolerance) {
                continue;
            }
            $d = levenshtein($key, (string) $k);
            if ($d < $bestDistance) {
                $bestDistance = $d;
                $best = $display;
            }
        }

        return $best === null ? ['unknown', null] : ['typo', $best];
    }
}
