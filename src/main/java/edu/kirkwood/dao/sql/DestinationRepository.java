package edu.kirkwood.dao.sql;

import edu.kirkwood.model.sql.DestinationEntity;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DestinationRepository extends JpaRepository<DestinationEntity, Integer> {
    /**
     * Finds destinations whose country name contains the given text, ignoring case
     * @param country The text to look for in the country name
     * @return A list of matching destinations
     */
    List<DestinationEntity> findByCountryContainingIgnoreCase(String country);
}
