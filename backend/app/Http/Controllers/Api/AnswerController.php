<?php

namespace App\Http\Controllers\Api;

use App\Game\RoomService;
use App\Http\Controllers\Controller;
use App\Models\Answer;
use Illuminate\Http\Request;

class AnswerController extends Controller
{
    public function __construct(private RoomService $rooms) {}

    public function contest(Request $request, Answer $answer)
    {
        $this->rooms->contest($answer, $request->user());

        return response()->noContent();
    }

    public function vote(Request $request, Answer $answer)
    {
        $data = $request->validate(['accept' => 'required|boolean']);
        $this->rooms->vote($answer, $request->user(), $data['accept']);

        return response()->noContent();
    }
}
