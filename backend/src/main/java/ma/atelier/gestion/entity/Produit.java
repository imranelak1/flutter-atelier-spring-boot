package ma.atelier.gestion.entity;

import jakarta.persistence.Entity;
import jakarta.validation.constraints.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Getter @Setter
public class Produit extends Element {
    @NotBlank @Size(max = 100)
    private String nom;

    @NotNull @PositiveOrZero @Digits(integer = 9, fraction = 2)
    private java.math.BigDecimal prix;

    @NotNull @PositiveOrZero
    private Integer quantite;

    @jakarta.persistence.ManyToOne
    private Categorie categorie;
}
