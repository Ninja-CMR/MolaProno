/**
 * Logic needed:
 * +3 points for correct winner
 * System "Classement par Phase" mentioned in prompt implies we might reset or filter points, but core logic is per match.
 */

export const calculatePoints = (prediction, matchResult) => {
    // prediction: 'team_a', 'draw', 'team_b'
    // matchResult: { score_a: number, score_b: number }
    if (!prediction || typeof matchResult.score_a !== 'number' || typeof matchResult.score_b !== 'number') {
        return 0;
    }

    let actualWinner = 'draw';
    if (matchResult.score_a > matchResult.score_b) {
        actualWinner = 'team_a';
    } else if (matchResult.score_b > matchResult.score_a) {
        actualWinner = 'team_b';
    }

    if (prediction === actualWinner) {
        return 3;
    }

    return 0;
};

// Helper for UI: Check if prediction is locked (5 mins before start)
export const isPredictionLocked = (matchStartAt) => {
    const now = new Date();
    const start = new Date(matchStartAt);
    const diffMs = start - now;
    const diffMinutes = diffMs / 60000;

    // Locked if less than 5 minutes remain or if match already started
    return diffMinutes <= 5;
};
