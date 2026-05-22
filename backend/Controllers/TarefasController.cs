using Microsoft.AspNetCore.Mvc;

[ApiController]
[Route("api/[controller]")]
public class TarefasController : ControllerBase
{
    private static List<Tarefa> tarefas = new List<Tarefa>
    {
        new Tarefa { Id = 1, Titulo = "Estudar C#", Concluida = false },
        new Tarefa { Id = 2, Titulo = "Criar API", Concluida = false },
        new Tarefa { Id = 3, Titulo = "Aprender Flutter", Concluida = false }
    };

    // GET: api/tarefas
    [HttpGet]
    public ActionResult<List<Tarefa>> GetTarefas()
    {
        return Ok(tarefas);
    }

    // GET: api/tarefas/1
    [HttpGet("{id}")]
    public ActionResult<Tarefa> GetTarefa(int id)
    {
        var tarefa = tarefas.Find(t => t.Id == id);
        if (tarefa == null) return NotFound();
        return Ok(tarefa);
    }

    // POST: api/tarefas
    [HttpPost]
    public ActionResult<Tarefa> CriarTarefa(Tarefa novaTarefa)
    {
        if (string.IsNullOrWhiteSpace(novaTarefa.Titulo))
            return BadRequest("O título da tarefa é obrigatório.");

        novaTarefa.Id = tarefas.Count > 0 ? tarefas.Max(t => t.Id) + 1 : 1;
        tarefas.Add(novaTarefa);
        return CreatedAtAction(nameof(GetTarefa), new { id = novaTarefa.Id }, novaTarefa);
    }

    // PUT: api/tarefas/1
    [HttpPut("{id}")]
    public ActionResult AtualizarTarefa(int id, Tarefa tarefaAtualizada)
    {
        var tarefa = tarefas.Find(t => t.Id == id);
        if (tarefa == null) return NotFound();
        tarefa.Titulo = tarefaAtualizada.Titulo;
        tarefa.Concluida = tarefaAtualizada.Concluida;
        return NoContent();
    }

    // DELETE: api/tarefas/1
    [HttpDelete("{id}")]
    public ActionResult DeletarTarefa(int id)
    {
        var tarefa = tarefas.Find(t => t.Id == id);
        if (tarefa == null) return NotFound();
        tarefas.Remove(tarefa);
        return NoContent();
    }
}