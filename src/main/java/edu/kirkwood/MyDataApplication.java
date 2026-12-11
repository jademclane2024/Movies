package edu.kirkwood;

import edu.kirkwood.dao.sql.SQLDestinationDAO;
import edu.kirkwood.dao.sql.SQLMovieDAO;
import edu.kirkwood.view.MainMenu;
import edu.kirkwood.view.Messages;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class MyDataApplication {

    public static void main(String[] args) {
        SpringApplication.run(MyDataApplication.class, args);
    }

//    @Bean
//    CommandLineRunner run(SQLMovieDAO movieDAO, SQLDestinationDAO destinationDAO) {
//        return args -> {
//            Messages.hello();
//            MainMenu.show(movieDAO, destinationDAO);
//            Messages.goodbye();
//        };
//    }
}

