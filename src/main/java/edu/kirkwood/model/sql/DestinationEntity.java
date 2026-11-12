package edu.kirkwood.model.sql;

import jakarta.persistence.*;

@Entity
@Table(name = "destinations")
public class DestinationEntity {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @Column(nullable = false)
    private String country;

    @Column(nullable = false)
    private String capital;

    @Column
    private String region;

    @Column(name = "currency_code")
    private String currencyCode;

    @Column
    private String language;

    protected DestinationEntity() {
    }

    public Integer getId() {
        return id;
    }

    public String getCountry() {
        return country;
    }

    public String getCapital() {
        return capital;
    }

    public String getRegion() {
        return region;
    }

    public String getCurrencyCode() {
        return currencyCode;
    }

    public String getLanguage() {
        return language;
    }

    @Override
    public String toString() {
        return "DestinationEntity{" +
                "id=" + id +
                ", country='" + country + '\'' +
                ", capital='" + capital + '\'' +
                ", region='" + region + '\'' +
                ", currencyCode='" + currencyCode + '\'' +
                ", language='" + language + '\'' +
                '}';
    }
}