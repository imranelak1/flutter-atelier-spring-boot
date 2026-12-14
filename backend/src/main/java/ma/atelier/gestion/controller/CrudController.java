package ma.atelier.gestion.controller;

import java.util.List;
import jakarta.validation.Valid;
import ma.atelier.gestion.entity.Element;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

/** Les cinq opérations communes aux trois ressources du catalogue. */
public abstract class CrudController<T extends Element> {
    private final JpaRepository<T, Long> repository;

    protected CrudController(JpaRepository<T, Long> repository) {
        this.repository = repository;
    }

    @GetMapping
    public List<T> getAll() {
        return repository.findAll(Sort.by("id"));
    }

    @GetMapping("/{id}")
    public T getById(@PathVariable Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    @PostMapping
    public T create(@Valid @RequestBody T data) {
        data.setId(null);
        resolveLinks(data);
        return repository.save(data);
    }

    @PutMapping("/{id}")
    public T update(@PathVariable Long id, @Valid @RequestBody T data) {
        getById(id);
        data.setId(id);
        resolveLinks(data);
        return repository.save(data);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        repository.delete(getById(id));
    }

    /** Remplace les références reçues par les objets réellement enregistrés. */
    protected void resolveLinks(T data) { }
}
