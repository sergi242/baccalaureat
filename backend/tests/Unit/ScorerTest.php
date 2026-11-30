<?php

namespace Tests\Unit;

use App\Game\Dictionary;
use App\Game\Scorer;
use App\Game\Text;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ScorerTest extends TestCase
{
    use RefreshDatabase;

    public function test_text_normalization_matches_the_app(): void
    {
        $this->assertSame('l oreal', Text::normalize("  L'Oréal "));
        $this->assertSame('coeur', Text::key('Cœur'));
        $this->assertSame('E', Text::firstLetter('Écureuil'));
    }

    public function test_dictionary_lookup(): void
    {
        $d = Dictionary::for('fr');
        $this->assertSame(['exact', 'Éléphant'], $d->lookup('animal', 'elephant'));
        $this->assertSame('exact', $d->lookup('animal', 'Chats')[0]);
        $this->assertSame(['typo', 'Hippopotame'], $d->lookup('animal', 'Hipopotame'));
        $this->assertSame('unknown', $d->lookup('animal', 'Chaise')[0]);
        $this->assertSame('exact', $d->lookup('celebrity', 'Einstein')[0]);
        $this->assertSame('Pays', $d->name('country'));
        $this->assertSame('Country', Dictionary::for('en')->name('country'));
    }

    public function test_scoring_rules(): void
    {
        $r = Scorer::score([
            1 => ['animal' => 'Panda', 'country' => 'Pérou', 'fruit' => 'Banane', 'custom:Instrument' => 'Piano'],
            2 => ['animal' => 'panda', 'country' => 'Portugal', 'fruit' => ''],
        ], 'P', ['animal', 'country', 'fruit', 'custom:Instrument'], Dictionary::for('fr'), [1 => ['custom:Instrument']]);

        $this->assertSame('shared', $r[1]['animal']['status']);
        $this->assertSame(0, $r[1]['animal']['points']); // duplicates score nothing
        $this->assertSame(10, $r[1]['country']['points']);
        $this->assertSame('wrong_letter', $r[1]['fruit']['status']);
        $this->assertSame('empty', $r[2]['fruit']['status']);
        $this->assertSame(10, $r[1]['custom:Instrument']['points']);
        $this->assertSame('empty', $r[2]['custom:Instrument']['status']);
    }

    public function test_server_dictionaries_match_the_app(): void
    {
        $app = base_path('../app/assets/dict');
        if (! is_dir($app)) {
            $this->markTestSkipped('app not next to backend');
        }
        foreach (['common', 'fr', 'en', 'es', 'pt'] as $f) {
            $this->assertFileEquals("$app/$f.json", resource_path("dict/$f.json"), "$f.json differs: copy app/assets/dict to backend/resources/dict");
        }
    }
}
