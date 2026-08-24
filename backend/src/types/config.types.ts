export interface AppConfig {
  port: number | string;
  db: {
    url: string;
  };
  jwt: {
    secret: string;
    expiresIn: string;
  };
  hashing: {
    saltRounds: number;
  };
}
