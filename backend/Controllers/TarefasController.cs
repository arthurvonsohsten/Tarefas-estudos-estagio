using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

[ApiController]
[Route("api/[controller]")]
public class TarefasController : ControllerBase
{
    private readonly AppDbContext _db;

    public TarefasController(AppDbContext db)
    {
        _db = db;
    }

    // GET: api/tarefas
    [HttpGet]
    public async Task<ActionResult<List<Tarefa>>> GetTarefas()
    {
        return Ok(await _db.Tarefas.ToListAsync());
    }

    // GET: api/tarefas/1
    [HttpGet("{id}")]
    public async Task<ActionResult<Tarefa>> GetTarefa(int id)
    {
        var tarefa = await _db.Tarefas.FindAsync(id);
        if (tarefa == null) return NotFound();
        return Ok(tarefa);
    }

    // POST: api/tarefas
    [HttpPost]
    public async Task<ActionResult<Tarefa>> CriarTarefa(Tarefa novaTarefa)
    {
        if (string.IsNullOrWhiteSpace(novaTarefa.Titulo))
            return BadRequest("O título da tarefa é obrigatório.");

        novaTarefa.CriadoEm = DateTime.UtcNow;
        _db.Tarefas.Add(novaTarefa);
        await _db.SaveChangesAsync();
        return CreatedAtAction(nameof(GetTarefa), new { id = novaTarefa.Id }, novaTarefa);
    }

    // PUT: api/tarefas/1
    [HttpPut("{id}")]
    public async Task<ActionResult> AtualizarTarefa(int id, Tarefa tarefaAtualizada)
    {
        var tarefa = await _db.Tarefas.FindAsync(id);
        if (tarefa == null) return NotFound();

        tarefa.Titulo = tarefaAtualizada.Titulo;
        tarefa.Concluida = tarefaAtualizada.Concluida;
        tarefa.Prazo = tarefaAtualizada.Prazo;

        await _db.SaveChangesAsync();
        return NoContent();
    }

    // DELETE: api/tarefas/1
    [HttpDelete("{id}")]
    public async Task<ActionResult> DeletarTarefa(int id)
    {
        var tarefa = await _db.Tarefas.FindAsync(id);
        if (tarefa == null) return NotFound();

        _db.Tarefas.Remove(tarefa);
        await _db.SaveChangesAsync();
        return NoContent();
    }
}
