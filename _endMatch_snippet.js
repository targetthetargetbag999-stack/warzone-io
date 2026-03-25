// Replace the _endMatch method's Supabase block in match.js with this
// to also upsert per-player stats

async _endMatch(winner) {
  this.state = STATES.ENDED;
  clearInterval(this.tickInterval);

  const results = Object.values(this.players).map(p => ({
    id: p.id,
    username: p.username,
    kills: p.kills,
    alive: p.alive,
  }));

  this.io.to(this.id).emit('matchEnd', {
    winner: winner ? { id: winner.id, username: winner.username } : null,
    results,
  });

  if (this.supabase) {
    try {
      // Save match record
      await this.supabase.from('matches').insert({
        match_id: this.id,
        winner: winner?.username || null,
        player_count: results.length,
        results,
        ended_at: new Date().toISOString(),
      });

      // Upsert each player's stats
      for (const r of results) {
        await this.supabase.rpc('upsert_player_stats', {
          p_username: r.username,
          p_kills: r.kills,
          p_won: r.username === winner?.username,
        });
      }
    } catch (e) {
      console.error('Supabase save error:', e.message);
    }
  }
}
